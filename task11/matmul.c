/* 2. ijk против ikj: промахи и байты из памяти (LLC-промахи x 64). ./matmul n */
#define REPS 2
#include "common.h"

__attribute__((noinline)) static void ijk(int n, const double *a, const double *b, double *c) {
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
            for (int k = 0; k < n; k++) c[i * n + j] += a[i * n + k] * b[k * n + j];
}
__attribute__((noinline)) static void ikj(int n, const double *a, const double *b, double *c) {
    for (int i = 0; i < n; i++)
        for (int k = 0; k < n; k++)
            for (int j = 0; j < n; j++) c[i * n + j] += a[i * n + k] * b[k * n + j];
}

int main(int argc, char **argv) {
    int n = argc > 1 ? atoi(argv[1]) : 1024;
    size_t N = (size_t)n * n, bytes = (N * 8 + 63) & ~(size_t)63;
    double *a = aligned_alloc(64, bytes), *b = aligned_alloc(64, bytes), *c = aligned_alloc(64, bytes);
    for (size_t i = 0; i < N; i++) { a[i] = (double)(i % 7); b[i] = (double)(i % 5); c[i] = 0; }
    double t, v[NCNT], it = (double)N * n;
    cnt_open();
    BENCH(t, v, ijk(n, a, b, c));
    printf("%d ijk %.3f %.4f %.4f %.4f %.2f\n", n, t, v[L1M] / it, v[L2M] / it, v[LLCM] / it, v[LLCM] * 64 / 1e9);
    BENCH(t, v, ikj(n, a, b, c));
    printf("%d ikj %.3f %.4f %.4f %.4f %.2f\n", n, t, v[L1M] / it, v[L2M] / it, v[LLCM] / it, v[LLCM] * 64 / 1e9);
    return 0;
}
