#!/usr/bin/env bash
# Задание 12: тесты под ASan+UBSan и valgrind, потом замеры → data/*.txt
set -eu
cd "$(dirname "$0")"
mkdir -p build data
SRC="vec.c list.c ring.c hmap.c"
W="-std=c11 -Wall -Wextra"
gcc -O1 -g $W -fsanitize=address,undefined -fno-sanitize-recover=all test.c $SRC -o build/test
gcc -O1 -g $W test.c $SRC -o build/test_plain
{
  echo "== ASan + UBSan + LSan"; build/test
  echo "== valgrind"; valgrind --leak-check=full --error-exitcode=1 build/test_plain 2>&1 | sed 's/==[0-9]*== //' | grep -E 'ок|heap usage|no leaks|ERROR'
} | tee data/test.txt
gcc -O2 $W bench.c $SRC -o build/bench
taskset -c 2 build/bench | tee data/bench.txt
