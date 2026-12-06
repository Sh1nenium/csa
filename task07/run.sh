#!/usr/bin/env bash
# всё задание: ./run.sh (~5 мин)
set -e
cd "$(dirname "$0")"
mkdir -p build asm data/raw
CF="-O2 -fno-tree-vectorize"
BR="$CF -fno-if-conversion -fno-if-conversion2"     # только branchy.c
R=5                                                  # запусков программы, дальше медиана

gcc $BR -c branchy.c -o build/branchy.o
gcc $BR -S -masm=intel -fno-asynchronous-unwind-tables branchy.c -o asm/branchy.s
for p in a_threshold b_small c_tricks d_bsearch; do
    gcc -Wall -Wextra $CF $p.c build/branchy.o -o build/$p
    gcc $CF -S -masm=intel -fno-asynchronous-unwind-tables $p.c -o asm/$p.s
done
gcc -Wall -Wextra $CF e_indirect.c -o build/e_indirect
gcc $CF -S -masm=intel -fno-asynchronous-unwind-tables e_indirect.c -o asm/e_indirect.s

for p in a_threshold:a b_small:b c_tricks:c d_bsearch:d e_indirect:e; do
    bin=${p%:*}; x=${p#*:}
    for r in $(seq $R); do taskset -c 2 ./build/$bin > data/raw/$x-$r.csv; done
    python3 agg.py data/$x.csv data/raw/$x-*.csv
done

echo "== C_miss: perf stat, sum_if x20 на 10^6 случайных"
for p in 0 50 100; do
    taskset -c 2 perf stat -x, -e cycles,branch-misses,task-clock ./build/a_threshold $p 2>&1 >/dev/null \
        | awk -F, -v p=$p '{printf "%s,%s,%s\n", p, $3, $1}'
done > data/cmiss.csv
python3 - <<'PY'
import csv
c = {}
for p, ev, v in csv.reader(open("data/cmiss.csv")):
    c[(int(p), ev.split(":")[0])] = float(v)
for p in (0, 50, 100):
    print(f"P={p:3d}: cycles {c[(p,'cycles')]/1e6:8.1f} M, branch-misses {c[(p,'branch-misses')]/1e6:6.2f} M")
d_cyc = c[(50, "cycles")] - c[(0, "cycles")]
d_miss = c[(50, "branch-misses")] - c[(0, "branch-misses")]
f = c[(50, "cycles")] / (c[(50, "task-clock")] * 1e-9)       # task-clock в нс
dt = (c[(50, "task-clock")] - c[(0, "task-clock")]) * 1e-9
# N_miss - прирост промахов относительно P=0: init (rnd, qsort) даёт свои ~4.8 M
print(f"C_miss = dcycles/dmiss = {d_cyc / d_miss:.1f} тактов;  dT/dmiss*f = {dt / d_miss * f:.1f} тактов (f = {f/1e9:.2f} ГГц)")
PY

echo "== E: выравнивание функций"
for al in 1 64; do
    gcc $CF -falign-functions=$al e_indirect.c -o build/e_align$al
    for r in $(seq $R); do taskset -c 2 ./build/e_align$al | grep -E '^const,(direct|fptr)'; done \
        | python3 -c "import sys,statistics as st; d={}
for l in sys.stdin: k,v=l.split(',')[1],float(l.split(',')[2]); d.setdefault(k,[]).append(v)
print('align=$al:', ', '.join(f'{k} {st.median(v):.3f} нс' for k,v in d.items()))"
done
echo "cold: $(nm -n build/e_indirect | grep -E ' T (bad_key|main|op0|via_switch)$' | tr '\n' ' ')"

echo "== F: PGO"
./pgo.sh > data/f.csv && cat data/f.csv

uv run plots.py
