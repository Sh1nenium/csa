#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
mkdir -p build data
F="-O3 -march=native -mavx2 -mfma -Wall -Wextra"
gcc $F -fno-tree-vectorize bench_masks.c masks.c -o build/bench -lm
gcc $F -fno-tree-vectorize variants.c masks.c -o build/variants
gcc $F variants.c masks.c -o build/variants_auto
gcc $F -g -fsanitize=address,undefined test.c masks.c -o build/test_san
gcc $F test.c masks.c -o build/test
gcc $F -fno-tree-vectorize -S masks.c -o build/masks.s
build/test
build/test_san
for n in 1048576 100000; do taskset -c 2 build/bench $n 15; done | tee data/bench.txt
{
  for n in 8192 1048576; do taskset -c 2 build/variants $n; done
  echo "== auto"; taskset -c 2 build/variants_auto 8192
} | tee data/variants.txt
for j in 0 1 2 3; do echo "вариант $j, 50%: $(perf stat -x, -e branch-misses:u taskset -c 2 build/variants 1048576 $j 500 2>&1 | cut -d, -f1) промахов на 100 x 2^20"; done | tee data/miss.txt
