#include <stdio.h>
__attribute__((noinline)) int sw(int k) {
    switch (k) {
    case 0: return 10;
    case 1: return 20;
    case 2: return 30;
    case 3: return 40;
    default: __builtin_unreachable();      /* обещаем: k только 0..3 */
    }
}
__attribute__((noinline)) int sw_checked(int k) {
    switch (k) {
    case 0: return 10;
    case 1: return 20;
    case 2: return 30;
    case 3: return 40;
    default: return -1;
    }
}
int main(int argc, char **argv) {
    (void)argv;
    int k = argc + 6;                        /* 7: нет такого case */
    printf("sw(%d) = %d, sw_checked(%d) = %d\n", k, sw(k), k, sw_checked(k));
    return 0;
}
