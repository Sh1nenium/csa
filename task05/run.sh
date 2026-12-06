#!/usr/bin/env bash

set -e
cd "$(dirname "$0")"
mkdir -p build data
python3 make_versions.py
for f in src/*.c; do
    gcc -O2 -g -std=c17 -Wall -Wextra -Wpedantic "$f" -o "build/$(basename "$f" .c)" -lm
done
for v in build/v* build/h_*; do
    echo -n "$v: "
    $v --n 512 --steps 100 --out build/a.txt && python3 check.py expected/512x100.txt build/a.txt | head -1
    $v --n 2048 --steps 200 --out build/b.txt && python3 check.py expected/2048x200.txt build/b.txt | head -1
done
python3 bench.py 10
uv run analyze.py
./perf.sh
python3 perf_table.py
