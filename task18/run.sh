#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
mkdir -p build data
F="-O3 -march=native -fopenmp -Wall -Wextra"
ISPC=${ISPC:-ispc}
gcc $F -fno-tree-vectorize bench_sinx.c sinx.c -o build/sinx_noauto -lm
gcc $F bench_sinx.c sinx.c -o build/sinx_auto -lm
gcc $F -fno-tree-vectorize -S sinx.c -o build/sinx.s
gcc $F -fopt-info-vec-optimized -fopt-info-vec-missed -c sinx.c -o /dev/null 2>&1 | grep -E 'sinx.c:(14|20):' | sort -u > data/vec.txt
lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core|L1d|L2|L3' > data/cpu.txt
export OMP_PROC_BIND=close OMP_PLACES=cores OMP_WAIT_POLICY=passive
for z in "" --ftz; do
  for m in scalar simd avx2 horner; do echo "$z $(OMP_NUM_THREADS=1 build/sinx_noauto --mode $m --iters 101 $z)"; done
  echo "$z auto $(OMP_NUM_THREADS=1 build/sinx_auto --mode scalar --iters 101 $z)"
  for m in omp omp_avx2 omp_horner; do echo "$z $(OMP_NUM_THREADS=4 build/sinx_noauto --mode $m --iters 101 $z)"; done
done | tee data/versions.txt
for n in 1 7 1000003; do for m in simd avx2 horner omp_avx2 omp_horner; do build/sinx_noauto --mode $m --n $n; done; done | tee data/tail.txt
for z in "" --ftz; do echo "$z $(perf stat -x, -e cpu/event=0xc1,umask=0x2/u build/sinx_noauto --mode avx2 $z 2>&1 > /dev/null | cut -d, -f1) ассистов"; done | tee data/assist.txt || true
for m in omp omp_avx2; do for p in 1 2 4 6 8 12 16; do echo "$(OMP_NUM_THREADS=$p build/sinx_noauto --mode $m --iters 151 --ftz)"; done; done | tee data/smt.txt
if command -v "$ISPC" > /dev/null; then
  for t in avx2-i32x8 avx512skx-x16; do
    "$ISPC" --woff --target=$t -O2 --pic sinx.ispc -o build/ispc.o
    gcc -O2 -D_POSIX_C_SOURCE=200809L driver.c build/ispc.o -lm -o build/ispc_$t
    echo "== $t"
    for m in foreach interleaved blocked; do for r in 1 2 3 4 5 6 7; do taskset -c 2 build/ispc_$t $m; done | sort -k4 | sed -n 4p; done
    for m in foreach interleaved blocked; do taskset -c 2 build/ispc_$t $m 1000003 10; done
  done | tee data/ispc.txt
else
  echo "нет ispc, часть B пропущена"
fi
