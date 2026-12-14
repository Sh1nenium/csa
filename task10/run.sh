#!/usr/bin/env bash
# Задание 10 → data/*.csv, stride.png, assoc.png, mlp.png  (~5 мин)
set -eu
cd "$(dirname "$0")"
mkdir -p build data
T="taskset -c 2"
gcc -O3 -march=native stride.c -o build/stride
gcc -O2 assoc.c -o build/assoc
gcc -O2 chase.c -o build/chase
echo "stride ns gbs" > data/stride.csv
for s in 1 2 4 8 16 32 64 128 256 512 1024 2048 4096; do $T build/stride $s | tee -a data/stride.csv; done
echo "S k cycles" > data/assoc.csv
for S in 4096 4160; do $T build/assoc $S | tee -a data/assoc.csv; done
echo "huge m ns cycles anon_huge_kb" > data/mlp.csv
for h in 0 1; do $T build/chase 30 $h | tee -a data/mlp.csv; done
cat /sys/kernel/mm/transparent_hugepage/enabled | tee data/thp.txt
for h in 0 1; do                                  # весь процесс, вместе с перемешиванием
  perf stat -x, -e dTLB-load-misses,cycles $T build/chase 28 $h 2>&1 >/dev/null | cut -d, -f1,3 | sed "s/^/huge=$h,/"
done | tee data/perf-tlb.txt
uv run -q plot.py
