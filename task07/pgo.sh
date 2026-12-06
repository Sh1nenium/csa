#!/usr/bin/env bash
# F. PGO: обычная сборка / профиль на P=50 (представительный) / профиль на P=0 (нет)
set -e
cd "$(dirname "$0")"
CF="-O2 -fno-tree-vectorize"
rm -rf build/prof_good build/prof_bad
gcc $CF -c f_pgo.c -o build/f_pgo.o && gcc build/f_pgo.o -o build/f_plain
for prof in good:50 bad:0; do
    name=${prof%:*}; p=${prof#*:}
    gcc $CF -fprofile-generate=build/prof_$name -c f_pgo.c -o build/f_pgo.o
    gcc -fprofile-generate=build/prof_$name build/f_pgo.o -o build/f_gen
    ./build/f_gen $p > /dev/null                       # тренировка
    gcc $CF -fprofile-use=build/prof_$name -c f_pgo.c -o build/f_pgo.o
    gcc build/f_pgo.o -o build/f_pgo_$name
done
for b in plain pgo_good pgo_bad; do objdump -d --no-show-raw-insn -M intel build/f_$b | awk "/<sum_if>:/,/ret/" > asm/f_$b.txt; done
echo "build,P,ns_per_el,miss_per_el"
for b in plain pgo_good pgo_bad; do
    for p in 0 50 100; do echo "$b,$(taskset -c 2 ./build/f_$b $p)"; done
done
