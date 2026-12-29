#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
mkdir -p build data
F="-O3 -march=native -mavx2 -mfma -Wall -Wextra"
gcc $F -fno-tree-vectorize bench_simd.c simd.c -o build/bench -lm
gcc $F -g -fsanitize=address,undefined test.c simd.c -o build/test_san -lm
gcc $F test.c simd.c -o build/test -lm
gcc $F -fno-tree-vectorize sweep.c simd.c -o build/novec
gcc $F sweep.c simd.c -o build/auto
gcc $F -ffast-math -c simd.c -o build/fast.o
gcc $F sweep.c build/fast.o -o build/fast
gcc $F -fno-tree-vectorize -S simd.c -o build/simd.s
gcc $F -fopt-info-vec-optimized -fopt-info-vec-missed -c simd.c -o /dev/null 2>&1 | grep -E 'simd.c:(7|13|20):' | sort -u > data/vec.txt
build/test
build/test_san
for n in 1 7 8 1023 1024 1025 1048576 10000000; do taskset -c 2 build/bench $n 15; done | tee data/bench.txt
for v in novec auto fast; do echo "== $v"; taskset -c 2 build/$v; done | tee data/sweep.txt
