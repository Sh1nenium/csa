#!/usr/bin/env bash
# Задание 8. Всё gcc-шное работает сразу; clang (MSan, uar) и valgrind — если установлены.
# Вывод: logs/*.txt, asm/*.s, 1_flags/flags.csv + flags.png
set -u
cd "$(dirname "$0")"
B=build; mkdir -p $B logs asm
T="taskset -c 2"
has() { command -v "$1" >/dev/null; }
fn() { awk "/^$1:/,/\tret/" | grep -vE '^\s*\.|endbr|^#|APP'; }   # asm одной функции
S="-S -masm=intel -fno-asynchronous-unwind-tables -o -"
run() { echo "\$ $*"; timeout 20 "$@" > $B/out 2>&1; local rc=$?; head -${HEADN:-25} $B/out; echo "[exit $rc]"; echo; }

# ---------- 1. Флаги ----------
p1() {
  echo "build,ns_per_el,text_bytes,vec_insns" > 1_flags/flags.csv
  for f in O0 O1 O2 O3 "O3 -march=native"; do
    name=$(echo "$f" | sed 's/ -march=/+/')
    gcc -$f 1_flags/optbench.c -o $B/opt
    gcc -$f $S 1_flags/optbench.c > asm/opt-${name}.s
    ns=$(for i in 1 2 3 4 5; do $T $B/opt; done | sort -n | sed -n 3p)
    txt=$(size $B/opt | awk 'NR==2{print $1}')
    vec=$(fn add_arrays < asm/opt-${name}.s | grep -cE 'padd|vpadd')
    echo "$name,$ns,$txt,$vec" | tee -a 1_flags/flags.csv
  done
  uv run -q 1_flags/plot.py
}

# ---------- 2. UB ----------
p2() {
  for f in 2_ub/*.c; do
    n=$(basename $f .c); echo "===== $n"
    for o in O0 O2; do gcc -$o -w $f -o $B/$n-$o; run $B/$n-$o; done
    gcc -O2 -w $S $f | awk '/^[a-z_]+:/{p=($1!="main:")} p' | grep -vE '^\s*\.|endbr|^[0-9]+:$|^elements:' > asm/$n-O2.s
    cat asm/$n-O2.s
    for o in O1 O2; do
      gcc -$o -g -w -fsanitize=undefined -fno-sanitize-recover=all $f -o $B/$n-ub-$o
      echo "-- UBSan -$o"; UBSAN_OPTIONS=print_stacktrace=1 HEADN=4 run $B/$n-ub-$o
    done
  done
}

# ---------- 3. ASan ----------
p3() {
  for n in heap stack global uaf uar; do
    echo "===== $n"
    for o in O0 O1; do
      gcc -$o -g -fsanitize=address -fno-omit-frame-pointer 3_asan/$n.c -o $B/asan-$n-$o
      echo "-- gcc -$o"; HEADN=14 run $B/asan-$n-$o
    done
  done
  echo "-- uar с detect_stack_use_after_return=1 (gcc)"
  ASAN_OPTIONS=detect_stack_use_after_return=1 HEADN=6 run $B/asan-uar-O1
  if has clang; then
    clang -O1 -g -fsanitize=address -fsanitize-address-use-after-return=always 3_asan/uar.c -o $B/asan-uar-clang
    echo "-- clang uar=always"; HEADN=8 run $B/asan-uar-clang
  else echo "clang нет: sudo apt install -y clang"; fi
  echo "-- без ASan, heap -O0"; gcc -O0 3_asan/heap.c -o $B/heap-plain; run $B/heap-plain
}

# ---------- 4. MSan / LSan / TSan ----------
p4() {
  echo "===== LSan (gcc)"; gcc -g -fsanitize=leak 4_msan_lsan_tsan/leak.c -o $B/leak; run $B/leak
  echo "===== ASan тоже ловит утечку"; gcc -g -fsanitize=address 4_msan_lsan_tsan/leak.c -o $B/leak-a; HEADN=8 run $B/leak-a
  echo "===== TSan (g++)"; g++ -O1 -g -fsanitize=thread 4_msan_lsan_tsan/race.cpp -o $B/race; HEADN=30 run $B/race
  echo "===== без TSan, 5 раз"; g++ -O2 4_msan_lsan_tsan/race.cpp -o $B/race-plain
  for i in 1 2 3 4 5; do timeout 5 $B/race-plain || echo "[зависло/упало $?]"; done
  echo "===== uninit без MSan"; gcc -O2 -w 4_msan_lsan_tsan/uninit.c -o $B/uninit; run $B/uninit
  if has clang; then
    for o in O0 O1; do
      clang -$o -g -fsanitize=memory -fsanitize-memory-track-origins 4_msan_lsan_tsan/uninit.c -o $B/uninit-m-$o
      echo "===== MSan (clang -$o)"; HEADN=12 run $B/uninit-m-$o
    done
    echo "-- main при clang -O1 -fsanitize=memory:"
    clang -O1 -fsanitize=memory $S 4_msan_lsan_tsan/uninit.c | fn main
  else echo "clang нет: MSan пропущен"; fi
}

# ---------- 5. Valgrind ----------
p5() {
  gcc -O1 -g -fPIC -shared 5_valgrind/lib.c -o $B/libbugplain.so
  gcc -O1 -g -fPIC -shared -fsanitize=address 5_valgrind/lib.c -o $B/libbugasan.so
  gcc -O1 -g 5_valgrind/main.c -L$B -lbugplain -Wl,-rpath,'$ORIGIN' -o $B/vg-plain
  gcc -O1 -g -fsanitize=address 5_valgrind/main.c -L$B -lbugasan -Wl,-rpath,'$ORIGIN' -o $B/vg-asan
  echo "===== lib без санитайзера"; run $B/vg-plain
  echo "===== lib с ASan"; HEADN=12 run $B/vg-asan
  gcc -O1 -g -fsanitize=address 5_valgrind/main.c -L$B -lbugplain -Wl,-rpath,'$ORIGIN' -o $B/vg-mainonly
  echo "===== ASan только в main, lib без"; run $B/vg-mainonly
  gcc -O2 -g 5_valgrind/cost.c -o $B/cost
  gcc -O2 -g -fsanitize=address 5_valgrind/cost.c -o $B/cost-asan
  gcc -O2 -g -fsanitize=undefined 5_valgrind/cost.c -o $B/cost-ubsan
  echo "===== цена (сумма 1e8)"
  echo -n "plain: "; $T $B/cost
  echo -n "asan:  "; $T $B/cost-asan
  echo -n "ubsan: "; $T $B/cost-ubsan
  if has valgrind; then
    echo "===== valgrind lib"; HEADN=30 run valgrind -q --leak-check=full $B/vg-plain
    echo -n "valgrind: "; $T valgrind -q $B/cost
  else echo "valgrind нет: sudo apt install -y valgrind"; fi
}

# ---------- 6. Алиасинг ----------
p6() {
  for o in O2 O3; do gcc -$o 6_alias/alias.c -o $B/alias-$o; echo "-- -$o"; $B/alias-$o; done
  echo "===== ub6_alias: strict aliasing"
  for f in "-O2" "-O2 -fno-strict-aliasing"; do gcc $f -w 2_ub/ub6_alias.c -o $B/a6; echo -n "$f: "; $B/a6; done
  echo "===== -fopt-info-vec (add / add_r)"
  gcc -O3 -fopt-info-vec-all -c 6_alias/alias.c -o /dev/null 2>&1 | grep -E 'alias.c:(3|6|10|13):[0-9]+: optimized|versioning' | sort -u
  gcc -O3 $S 6_alias/alias.c > asm/alias-O3.s
  for f in add add_r; do echo "-- $f: $(fn $f < asm/alias-O3.s | wc -l) строк asm"; done
}

# ---------- 7. Контракты ----------
p7() {
  g++ -std=c++23 -O2 7_contracts/half.cpp -o $B/half && $B/half
  g++ -std=c++23 -O2 $S 7_contracts/half.cpp > asm/half.s
  echo "-- half"; fn _Z4halfi < asm/half.s; echo "-- half_assume"; fn _Z11half_assumei < asm/half.s
  echo "===== aligned"
  gcc -O2 7_contracts/aligned.c -o $B/al && run $B/al
  gcc -O2 -fsanitize=undefined 7_contracts/aligned.c -o $B/al-ub && HEADN=4 run $B/al-ub
  echo "===== unreachable"
  gcc -O2 7_contracts/unreachable.c -o $B/unr && run $B/unr
  gcc -O2 $S 7_contracts/unreachable.c > asm/unreachable.s
  echo "-- sw"; fn sw < asm/unreachable.s; echo "-- sw_checked"; fn sw_checked < asm/unreachable.s
  gcc -O2 -fsanitize=undefined 7_contracts/unreachable.c -o $B/unr-ub && HEADN=4 run $B/unr-ub
}

# ---------- 8. inline asm ----------
p8() {
  gcc -O2 -Wall 8_asm/asm.c -o $B/asm && $T $B/asm
  gcc -O2 $S 8_asm/asm.c > asm/asm.s
  for f in add_asm add_c two_nv two_v mem_v mem_clb; do echo "-- $f"; fn $f < asm/asm.s; done
}

for p in ${@:-1 2 3 4 5 6 7 8}; do
  echo "######## часть $p"; p$p 2>&1 | tee logs/part$p.txt
done
