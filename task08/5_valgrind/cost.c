/* CPU-bound: сумма 10^8 int, 5 прогонов, медиана */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#define N 100000000
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec * 1e-9; }
static int cmp(const void *a, const void *b) { double x = *(const double *)a, y = *(const double *)b; return (x > y) - (x < y); }
int main(void) {
    int *v = malloc((size_t)N * sizeof *v);
    for (int i = 0; i < N; i++) v[i] = i & 0xff;
    double t[5]; long s = 0;
    for (int r = 0; r < 5; r++) {
        double t0 = now();
        for (int i = 0; i < N; i++) s += v[i];
        t[r] = now() - t0;
    }
    qsort(t, 5, sizeof *t, cmp);
    printf("%.4f s (sum %ld)\n", t[2], s);
    free(v);
    return 0;
}
