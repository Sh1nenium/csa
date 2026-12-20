#!/usr/bin/env bash
# Задание 11 → data/*, transpose.png
set -eu
cd "$(dirname "$0")"
mkdir -p build data
T="taskset -c 2"
W="-Wall -Wextra"
gcc -O2 $W transpose.c -o build/transpose
gcc -O2 $W matmul.c -o build/matmul
gcc -O2 $W aos_soa.c -o build/aos
gcc -O3 -march=native -ffast-math $W aos_soa.c -o build/aos_fast
gcc -O3 -march=native $W align.c -o build/align256
gcc -O3 -march=native -mprefer-vector-width=512 $W align.c -o build/align512
echo "n version b ms L1 L2 LLC" > data/transpose.csv
for n in 4096 4112; do $T build/transpose $n | tee -a data/transpose.csv; done
echo "n order s L1 L2 LLC GB" > data/matmul.csv
for n in 512 1024 1040; do $T build/matmul $n | tee -a data/matmul.csv; done
{ echo "== -O2"; $T build/aos; echo "== -O3 -march=native -ffast-math"; $T build/aos_fast; } | tee data/aos.txt
{ echo "== ymm"; $T build/align256; echo "== zmm"; $T build/align512; } | tee data/align.txt
uv run -q plot.py
