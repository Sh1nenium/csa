#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

float sum_f32_scalar(const float *, size_t), sum_f32_avx2(const float *, size_t);
float sum_f32_x1(const float *, size_t), sum_f32_x2(const float *, size_t), sum_f32_x4(const float *, size_t);
uint32_t sum_u32_scalar(const uint32_t *, size_t), sum_u32_avx2(const uint32_t *, size_t);
int32_t argmin_i32_scalar(const int32_t *, size_t), argmin_i32_avx2(const int32_t *, size_t);

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec + (double)t.tv_nsec * 1e-9;
}
static int cmp(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

static volatile double sink;
#define TIME(f, p) do { \
    double t[15]; \
    size_t k = 1 + 20000000 / n; \
    sink = (double)f(p, n); \
    for (int r = 0; r < 15; r++) { \
        double t0 = now(); \
        for (size_t q = 0; q < k; q++) sink = (double)f(p, n); \
        t[r] = (now() - t0) / (double)(k * n) * 1e9; \
    } \
    qsort(t, 15, 8, cmp); \
    printf("%-18s %9zu %7.3f ns/el %7.1f GB/s\n", #f, n, t[7], 4 / t[7]); \
} while (0)

int main(void) {
    const size_t N = 10000000, sizes[] = {8192, 65536, 1048576, N};
    float *f = malloc(N * 4);
    int32_t *a = malloc(N * 4);
    for (size_t i = 0; i < N; i++) {
        f[i] = (float)(rand() % 2001 - 1000) / 1000;
        a[i] = rand();
    }
    for (int s = 0; s < 4; s++) {
        size_t n = sizes[s];
        TIME(sum_f32_scalar, f);
        TIME(sum_f32_x1, f);
        TIME(sum_f32_x2, f);
        TIME(sum_f32_x4, f);
        TIME(sum_f32_avx2, f);
        TIME(sum_u32_scalar, (uint32_t *)a);
        TIME(sum_u32_avx2, (uint32_t *)a);
        TIME(argmin_i32_scalar, a);
        TIME(argmin_i32_avx2, a);
    }
}
