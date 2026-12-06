#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define N 1000000
#define RUNS 5

int32_t a[N], b[N], c[N];
volatile int32_t sink;

__attribute__((noinline))
void add_arrays(int32_t *x, const int32_t *y, const int32_t *z, size_t n) {
    for (size_t i = 0; i < n; i++)
        x[i] = y[i] + z[i];
}

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

static int cmp(const void *p, const void *q) {
    double u = *(const double *)p, v = *(const double *)q;
    return (u > v) - (u < v);
}

int main(void) {
    for (int i = 0; i < N; i++) { b[i] = i; c[i] = 2 * i; }
    double t[RUNS];
    add_arrays(a, b, c, N);                    /* прогрев: страницы a уже отображены */
    for (int r = 0; r < RUNS; r++) {
        double t0 = now();
        add_arrays(a, b, c, N);
        t[r] = now() - t0;
    }
    sink = a[N - 1];                           /* результат наблюдаем */
    qsort(t, RUNS, sizeof *t, cmp);
    /* медиана: устойчива к одиночным выбросам (прерывание, смена частоты) */
    printf("%.4f\n", t[RUNS / 2] * 1e9 / N);
    return 0;
}
