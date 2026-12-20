/* 4. sizeof/alignof и цена невыровненного буфера: a[i] += 1 со сдвигом 0 и 4 байта */
#include "common.h"
#include <stdalign.h>

struct A { char c; int i; };
struct B { char c; double d; char e; };
struct B2 { double d; char c, e; };              /* те же поля, другой порядок */
struct C { char c; short s; int i; double d; };
struct __attribute__((packed)) P { char c; double d; };
struct L { alignas(64) int x; };

__attribute__((noinline)) static void inc(float *a, size_t n) {
    for (size_t i = 0; i < n; i++) a[i] += 1.0f;
}

int main(void) {
#define S(T) printf("%-10s sizeof %2zu alignof %2zu\n", #T, sizeof(struct T), alignof(struct T))
    S(A); S(B); S(B2); S(C); S(P); S(L);
    cnt_open();
    static const size_t kb[] = {16, 256, 4096, 262144};
    for (int q = 0; q < 4; q++) {
        size_t n = kb[q] * 1024 / 4 - 16;
        char *buf = aligned_alloc(64, kb[q] * 1024 + 64);
        memset(buf, 0, kb[q] * 1024 + 64);
        long rep = (long)(400000000 / n) + 1;
        double t[2], c[NCNT];            /* счётчики тут не печатаем */
        for (int o = 0; o < 2; o++)
            BENCH(t[o], c, for (long r = 0; r < rep; r++) inc((float *)(buf + 4 * o), n));
        printf("%7zu КБ: выровн. %.4f нс/эл, +4 Б %.4f, x%.2f\n", kb[q],
               t[0] * 1e9 / rep / n, t[1] * 1e9 / rep / n, t[1] / t[0]);
        (void)c;
        free(buf);
    }
    return 0;
}
