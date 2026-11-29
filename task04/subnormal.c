/* 3. цена субнормальных: одинаковый цикл, разные данные */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <xmmintrin.h>

#define LEN  4096       /* 16 КБ - влезает в L1, меряем арифметику, не память */
#define REPS 20000
#define RUNS 5

static float a[LEN];

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

/* k приходит снаружи, компилятор не знает, что это 1.0 */
__attribute__((noinline)) static void mul(float k) {
    for (int r = 0; r < REPS; r++)
        for (int i = 0; i < LEN; i++)
            a[i] *= k;
}

static double bench(float x, float k) {
    double t[RUNS];
    for (int r = 0; r < RUNS; r++) {
        for (int i = 0; i < LEN; i++) a[i] = x;   /* заново каждый запуск */
        double t0 = now();
        mul(k);
        t[r] = now() - t0;
    }
    for (int i = 1; i < RUNS; i++)                /* сортировка вставками -> медиана */
        for (int j = i; j > 0 && t[j] < t[j - 1]; j--) {
            double tmp = t[j]; t[j] = t[j - 1]; t[j - 1] = tmp;
        }
    return t[RUNS / 2];
}

int main(int argc, char **argv) {
    float k = argc > 1 ? strtof(argv[1], 0) : 1.0f;

    printf("| режим | 1.0 | 1e-38 (субнорм.) | во сколько раз |\n|---|---|---|---|\n");
    double n = bench(1.0f, k), s = bench(1e-38f, k);
    printf("| обычный | %.4f | %.4f | %.1f |\n", n, s, s / n);

    _mm_setcsr(_mm_getcsr() | 0x8040);            /* FTZ (бит 15) + DAZ (бит 6) */
    n = bench(1.0f, k), s = bench(1e-38f, k);
    printf("| FTZ/DAZ | %.4f | %.4f | %.1f |\n", n, s, s / n);
    printf("a[0] после FTZ/DAZ = %g\n", a[0]);
    return 0;
}
