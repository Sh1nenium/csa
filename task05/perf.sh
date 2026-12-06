#!/usr/bin/env bash
# счётчики и профиль -> data/
set -e
cd "$(dirname "$0")"
EV=task-clock,cycles,instructions,branches,branch-misses,cache-references,cache-misses,page-faults
ARGS="--n 2048 --steps 200 --out /dev/null"
for v in v1_fix v6_u8; do        # baseline и финал: -r 5, как в задании
    taskset -c 2 perf stat -r 5 -e $EV build/$v $ARGS 2> data/perf-$v-r5.txt
done
for v in v0_orig v2_rows v3_lut v4_stats v5_swap h_ftz; do
    taskset -c 2 perf stat -x, -e $EV build/$v $ARGS 2> data/perf-$v.csv
done
for v in v1_fix v6_u8; do
    taskset -c 2 perf stat -x, -e $EV build/$v $ARGS 2> data/perf-$v.csv
done
# профиль baseline: -F 250, иначе dwarf-стеки за 40 с - гигабайты
perf record -F 250 -g --call-graph dwarf -o build/perf.data build/v1_fix $ARGS 2>/dev/null
perf report -i build/perf.data --stdio --no-children 2>/dev/null | grep -E '^ +[0-9.]+%' | head -12 > data/report-v1.txt
perf record -F 999 -o build/perf6.data build/v6_u8 $ARGS 2>/dev/null
perf report -i build/perf6.data --stdio --no-children 2>/dev/null | grep -E '^ +[0-9.]+%' | head -12 > data/report-v6.txt
