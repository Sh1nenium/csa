#!/usr/bin/env bash
# Задание 9 → data/memlat.csv, data/bw.csv, memory-latency.png, bandwidth.png  (~5 мин)
set -eu
cd "$(dirname "$0")"
mkdir -p build data
T="taskset -c 2"
gcc -O2 memlat.c -o build/memlat -lm
gcc -O3 -march=native bandwidth.c -o build/bandwidth -lm
lscpu | grep -iE 'model name|cache' > data/lscpu.txt
echo "e bytes ns cycles ghz" > data/memlat.csv
for e in $(seq 12 0.25 30); do $T build/memlat $e | tee -a data/memlat.csv; done
echo "e bytes read_u8 read_u64 write_u8 memset" > data/bw.csv
for e in $(seq 12 0.5 30); do $T build/bandwidth $e | tee -a data/bw.csv; done
uv run -q plot.py
