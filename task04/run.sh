#!/usr/bin/env bash
# всё задание: ./run.sh
set -e
cd "$(dirname "$0")"
mkdir -p asm
X="gcc -O2 -S -masm=intel -fno-asynchronous-unwind-tables"
R="riscv64-linux-gnu-gcc -O2 -march=rv64gc -S"

echo "== 1. float по битам"
gcc -O2 bits.c -o bits && ./bits

echo; echo "== 2. суммы"
gcc -O2 sums.c -lm -o sums && ./sums

echo; echo "== 3. субнормальные"
gcc -O2 subnormal.c -o subnormal && ./subnormal 1.0

echo; echo "== 4. FMA"
gcc -O2           fma.c -o fma_plain && echo -n "-O2:                 " && ./fma_plain
gcc -O2 -mfma     fma.c -o fma_fma   && echo -n "-O2 -mfma:           " && ./fma_fma
gcc -O2 -mfma -std=c17 fma.c -o fma_c17 && echo -n "-O2 -mfma -std=c17:  " && ./fma_c17
$X           fma.c -o asm/fma-x86.s
$X -mfma     fma.c -o asm/fma-x86-fma.s
$R           fma.c -o asm/fma-rv.s

echo; echo "== 5. fp_examples"
gcc -O2 fp_examples.c -lm -o fp_examples && ./fp_examples
$X fp_examples.c -o asm/fp_examples-x86.s
$R fp_examples.c -o asm/fp_examples-rv.s
