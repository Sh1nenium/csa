#!/usr/bin/env bash
# Задание 13 → data/*, search.png, sort.png  (~5 мин, до 1.3 ГБ RAM)
set -eu
cd "$(dirname "$0")"
mkdir -p build data
T="taskset -c 2"
F="-O3 -march=native -Wall -Wextra"
python3 gen_net.py > net16.h
g++ $F search.cpp -o build/search
gcc $F hash.c -o build/hash
g++ $F sort.cpp -o build/sort
gcc $F bfs.c -o build/bfs
echo "n version ns LLC branch L1" > data/search.csv
$T build/search | tee -a data/search.csv
$T build/hash | tee data/hash.txt
$T build/sort | tee data/sort.txt
$T build/bfs | tee data/bfs.txt
uv run -q plot.py
