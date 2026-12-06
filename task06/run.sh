#!/usr/bin/env bash
# всё задание: ./run.sh
set -e
cd "$(dirname "$0")"
mkdir -p asm data

echo "== A. imul: латентность и пропускная способность"
gcc -O2 asm_bench.c -o asm_bench
gcc -O2 -S -masm=intel -fno-asynchronous-unwind-tables asm_bench.c -o asm/asm_bench.s
N=1000000
for mode in 1 2; do
    cyc=$(taskset -c 2 perf stat -x, -r 5 -e cycles ./asm_bench $N $mode 2>&1 >/dev/null | grep cycles | cut -d, -f1)
    python3 -c "m={1:'L (лат.)',2:'r (обр. проп.)'}[$mode]; print(f'{m}: cycles={$cyc}  -> {$cyc/(16*$N):.3f} такта/imul')"
done

echo; echo "== B. ILP (-fno-tree-vectorize)"
gcc -O2 -fno-tree-vectorize -DN=8192    ilp.c -lm -o ilp-small
gcc -O2 -fno-tree-vectorize -DN=1000000 ilp.c -lm -o ilp-large
gcc -O2 -fno-tree-vectorize -S -masm=intel -fno-asynchronous-unwind-tables ilp.c -o asm/ilp.s
taskset -c 2 ./ilp-small > data/ilp-small-check.txt   # maxdiff и суммы
taskset -c 2 ./ilp-large > data/ilp-large-check.txt
grep -E 'maxdiff|diff' data/ilp-small-check.txt data/ilp-large-check.txt
R=9   # медиана 9 запусков программы (каждый - медиана 5 внутренних)
echo "-- N=8192";    python3 med.py $R ./ilp-small | tee data/ilp-small.txt
echo "-- N=1000000"; python3 med.py $R ./ilp-large | tee data/ilp-large.txt

# llvm-mca: модель Tiger Lake (i5-11400H), только внутренние циклы
gcc -O2 -march=tigerlake -fno-tree-vectorize -S ilp.c -o asm/ilp-tgl.s
gcc -O2 -march=tigerlake -fno-tree-vectorize -DN=8192 ilp.c -lm -o ilp-small-tgl
echo; echo "-- N=8192, -march=tigerlake (с FMA) - для сравнения с llvm-mca"
python3 med.py $R ./ilp-small-tgl | tee data/ilp-small-tgl.txt
if command -v llvm-mca >/dev/null; then
    for f in mca/*.s; do
        echo; echo "== llvm-mca $f"
        llvm-mca -mcpu=tigerlake -iterations=100 "$f" | sed -n '1,12p'
    done
else
    echo; echo "llvm-mca нет: sudo apt install llvm"
fi
