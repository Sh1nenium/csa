#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
mkdir -p build data
F="-O3 -march=native -Wall -Wextra"
gcc $F -fopenmp bench_sinx.c sinx.c -o build/sinx -lm
gcc $F -fopenmp -fno-tree-vectorize bench_sinx.c sinx.c -o build/sinx_noauto -lm
gcc $F -fno-tree-vectorize ilp_sum.c -o build/ilp_sum
gcc $F -fno-tree-vectorize -S ilp_sum.c -o build/ilp_sum.s
export OMP_PROC_BIND=close OMP_PLACES=cores OMP_WAIT_POLICY=passive
for z in "" --ftz; do
  for t in 1 2 4 6 8 12; do OMP_NUM_THREADS=$t build/sinx --mode omp --iters 151 $z; done |
    awk -v z="$z" '{split($2,p,"="); split($5,m,"="); if(!b)b=m[2]; s=b/m[2]; q=p[2]
      printf "%s p=%-2d T=%.2f ms S=%.2f E=%.2f", z, q, m[2]*1e3, s, s/q; if(q>1)printf " 1-f=%.3f",(1/s-1/q)/(1-1/q); print ""}'
done | tee data/scaling.txt
OMP_WAIT_POLICY=active OMP_NUM_THREADS=12 build/sinx --mode omp --iters 151 | tee data/active.txt
for w in passive active; do for n in 256 1024 16384 1048576; do for m in scalar omp; do
  echo "$w $(OMP_WAIT_POLICY=$w OMP_NUM_THREADS=4 build/sinx --mode $m --n $n --iters 301)"
done; done; done | tee data/sizes.txt
{
  taskset -c 2 build/ilp_sum
  for z in "" --ftz; do for m in scalar unroll4; do echo "$z $(OMP_NUM_THREADS=1 taskset -c 2 build/sinx_noauto --mode $m --iters 51 $z)"; done; done
} | tee data/ilp.txt
for k in 1 4 8; do
  echo "== sum$k"
  awk -v f="sum$k:" '$1==f{on=1} on&&/^\.L[0-9]+:/{l=substr($1,1,length($1)-1); b=""} on{b=b$0"\n"} on&&/^\tj/&&$2==l{printf "%s",b; exit}' build/ilp_sum.s | tee build/loop$k.s
  llvm-mca -mcpu=tigerlake -iterations=100 build/loop$k.s | grep -E 'IPC|Block RThroughput|Total Cycles'
done | tee data/mca.txt
