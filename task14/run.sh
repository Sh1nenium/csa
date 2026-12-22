#!/usr/bin/env bash
# Задание 14 → data/*, merge.png. Файл 2 ГБ, RAM ограничена cgroup'ом до 512 МБ.
# Нужно ~7 ГБ на диске (tmp/ удаляется в конце), ~10 мин.
set -eu
cd "$(dirname "$0")"
mkdir -p build data tmp
trap 'rm -rf tmp' EXIT
N=$((1 << 28)); M=$((1 << 24)); SMALL=$((1 << 25))          # 2 ГБ, кусок 128 МБ, 256 МБ для sort
LIM="systemd-run --user --scope -q -p MemoryMax=512M -p MemorySwapMax=0"
gcc -O2 -Wall -Wextra extsort.c -o build/extsort
gcc -O2 -Wall -Wextra tool.c -o build/tool

# мелкие проверки: пусто, 1 число, хвост короче куска, хвост слияния
for n in 0 1 1000 12345; do for k in 2 3 16; do
  build/tool gen tmp/t $n; build/extsort tmp/t tmp/o 100 $k 7 > /dev/null
  [ "$(build/tool check tmp/o)" = "$(build/tool sum tmp/t)" ] || { echo "ОШИБКА n=$n k=$k"; exit 1; }
done; done
[ -z "$(ls tmp | grep run || true)" ] || { echo "остались временные файлы"; exit 1; }

build/tool gen tmp/in $N
want=$(build/tool sum tmp/in)
echo "k B_bytes runs passes split_s merge_s total_s cpu_s read_GB write_GB GBps" > data/ext.csv
ext() { $LIM build/extsort tmp/in tmp/out $M $1 $2 | tee -a data/ext.csv; [ "$(build/tool check tmp/out)" = "$want" ]; rm tmp/out; }
for k in 2 4 8 16; do ext $k 131072; done                   # буфер 1 МБ
for b in 64 512 8192; do ext 16 $b; done                    # 512 Б, 4 КБ, 64 КБ

{
  echo "== весь файл в RAM, без лимита"; build/tool inmem tmp/in tmp/out; [ "$(build/tool check tmp/out)" = "$want" ]; rm tmp/out tmp/in
  echo "== 2^25 чисел (256 МБ бинарно, 570 МБ hex-текстом), лимит 512 МБ"
  build/tool gen tmp/in $SMALL; build/tool text tmp/in tmp/in.txt
  echo "extsort: $($LIM build/extsort tmp/in tmp/out $M 16 131072)"
  export LC_ALL=C
  for S in 256M 64M; do for s in sort gnusort; do command -v $s > /dev/null || continue
    for p in 1 12; do
      t0=$(date +%s.%N)
      if $LIM $s -S $S --parallel=$p -T tmp tmp/in.txt -o tmp/out.txt 2> tmp/err; then r=$(sort -c tmp/out.txt && echo ok); else r="упал: $(head -c 100 tmp/err)"; fi
      echo "$($s --version | head -1), -S $S, потоков $p: $(echo "$(date +%s.%N) - $t0" | bc) с, $r"; rm -f tmp/out.txt
    done
  done; done
} 2>&1 | tee data/compare.txt
uv run -q plot.py
