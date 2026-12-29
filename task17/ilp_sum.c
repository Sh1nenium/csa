#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec + (double)t.tv_nsec * 1e-9;
}
static int cmp(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

#define SUM(K) \
__attribute__((noinline)) float sum##K(const float *a, size_t n) { \
    float s[K] = {0}; \
    size_t i = 0; \
    for (; i + K <= n; i += K) \
        _Pragma("GCC unroll 16") for (size_t j = 0; j < K; j++) s[j] += a[i + j]; \
    for (; i < n; i++) s[0] += a[i]; \
    for (size_t j = 1; j < K; j++) s[0] += s[j]; \
    return s[0]; \
}
SUM(1)
SUM(2)
SUM(4)
SUM(8)
SUM(16)

int main(void) {
    float (*f[])(const float *, size_t) = {sum1, sum2, sum4, sum8, sum16};
    const size_t N = 10000000, sizes[] = {8192, N};
    float *a = malloc(N * 4);
    for (size_t i = 0; i < N; i++) a[i] = (float)(i % 3) - 1;
    for (int z = 0; z < 2; z++) {
        size_t n = sizes[z], reps = 1 + 20000000 / n;
        for (int j = 0; j < 5; j++) {
            double t[15];
            volatile float s = f[j](a, n);
            for (int r = 0; r < 15; r++) {
                double t0 = now();
                for (size_t q = 0; q < reps; q++) s = f[j](a, n);
                t[r] = (now() - t0) / (double)reps;
            }
            qsort(t, 15, 8, cmp);
            float want = 0;
            for (size_t i = 0; i < n; i++) want += a[i];
            printf("n=%-9zu acc=%-2d %.6f s %.3f ns/el checksum=%g %s\n", n, 1 << j, t[7], t[7] / (double)n * 1e9,
                   s, s == want ? "PASS" : "FAIL");
        }
    }
}
