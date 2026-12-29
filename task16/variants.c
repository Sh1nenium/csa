#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "masks.h"

static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec + (double)t.tv_nsec * 1e-9;
}
static int cmp(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

static volatile size_t sink;
#define TIME(call) do { \
    double t[15]; \
    size_t k = 1 + 4000000 / n; \
    sink = (size_t)(call); \
    for (int r = 0; r < 15; r++) { \
        double t0 = now(); \
        for (size_t q = 0; q < k; q++) sink = (size_t)(call); \
        t[r] = (now() - t0) / (double)(k * n) * 1e9; \
    } \
    qsort(t, 15, 8, cmp); \
    printf(" %8.3f", t[7]); \
} while (0)

int main(int argc, char **argv) {
    size_t n = strtoull(argv[1], 0, 10);
    int32_t *a = malloc(n * 4), *out = malloc(n * 4);
    unsigned s = 2463534242u;
    for (size_t i = 0; i < n; i++) {
        s ^= s << 13, s ^= s >> 17, s ^= s << 5;
        a[i] = (int32_t)(s % 1000);
    }
    memset(out, 0, n * 4);
    compress_fn *f[] = {compress_lt_scalar, compress_lt_branchless, compress_lt_bits, compress_lt_avx2, compress_lt_avx512};
    if (argc > 2) {
        for (int r = 0; r < 100; r++) sink = f[atoi(argv[2])](a, n, atoi(argv[3]), out);
        return 0;
    }
    printf("n=%zu, ns/el\n%5s %8s %8s %8s | %8s %8s %8s %8s %8s\n", n, "keep%", "cnt_sc", "cnt_avx2", "cnt_512",
           "scalar", "brless", "bits", "perm", "avx512");
    const int xs[] = {0, 10, 100, 500, 900, 1000};
    for (int t = 0; t < 6; t++) {
        int32_t x = xs[t];
        printf("%5.0f", x / 10.0);
        TIME(count_lt_scalar(a, n, x));
        TIME(count_lt_avx2(a, n, x));
        TIME(count_lt_avx512(a, n, x));
        printf(" |");
        for (int j = 0; j < 5; j++) TIME(f[j](a, n, x, out));
        puts("");
    }
    printf("argmin scalar/avx2");
    TIME(argmin_scalar(a, n));
    TIME(argmin_avx2(a, n));
    puts("");
}
