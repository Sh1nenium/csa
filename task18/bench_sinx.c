#define _POSIX_C_SOURCE 200809L
#include <immintrin.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#ifdef _OPENMP
#include <omp.h>
#endif

typedef void fn(int n, int terms, const float *x, float *result);
fn sinx_scalar, sinx_simd, sinx_avx2, sinx_horner, sinx_omp, sinx_omp_avx2, sinx_omp_horner;

static const struct { const char *name; fn *f; } modes[] = {
    {"scalar", sinx_scalar},
    {"simd", sinx_simd},
    {"avx2", sinx_avx2},
    {"horner", sinx_horner},
    {"omp", sinx_omp},
    {"omp_avx2", sinx_omp_avx2},
    {"omp_horner", sinx_omp_horner},
};

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec + (double)ts.tv_nsec * 1e-9;
}

static int cmp_double(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

static uint32_t xorshift32(uint32_t *state) {
    uint32_t x = *state;
    x ^= x << 13; x ^= x >> 17; x ^= x << 5;
    return *state = x;
}

int main(int argc, char **argv) {
    int n = 1 << 20, terms = 10, iters = 7, mode = 0;
    for (int i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "--n") && i + 1 < argc) n = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--terms") && i + 1 < argc) terms = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--iters") && i + 1 < argc) iters = atoi(argv[++i]);
        else if (!strcmp(argv[i], "--ftz")) _mm_setcsr(_mm_getcsr() | 0x8040);
        else if (!strcmp(argv[i], "--mode") && i + 1 < argc)
            for (i++, mode = (int)(sizeof modes / sizeof *modes) - 1; mode && strcmp(argv[i], modes[mode].name); mode--) {}
    }
    if (n <= 0 || terms < 1 || iters < 1) return 2;

    float *x = malloc((size_t)n * sizeof(float));
    float *result = malloc((size_t)n * sizeof(float));
    double *times = malloc((size_t)iters * sizeof(double));
    if (!x || !result || !times) return 2;

    uint32_t state = 2463534242u;
    for (int i = 0; i < n; i++) {
        uint32_t r = xorshift32(&state);
        x[i] = ((float)(r & 0xFFFFu) / 32767.5f) - 1.0f;
    }

    for (int r = 0; r < iters; r++) {
        double t0 = now();
        modes[mode].f(n, terms, x, result);
        times[r] = now() - t0;
    }
    qsort(times, (size_t)iters, sizeof(double), cmp_double);
    double median = (iters % 2) ? times[iters / 2]
        : 0.5 * (times[iters / 2 - 1] + times[iters / 2]);

    double max_err = 0.0;
    for (int i = 0; i < n; i++) {
        double err = fabs((double)result[i] - sin((double)x[i]));
        if (!isfinite(err) || err > max_err)
            max_err = isfinite(err) ? err : INFINITY;
    }

    int threads = 1;
#ifdef _OPENMP
    threads = omp_get_max_threads();
#endif
    printf("mode=%s threads=%d n=%d terms=%d median=%.6f s speed=%.2f Melem/s max_abs_err=%.3e\n",
           modes[mode].name, threads, n, terms, median,
           median > 0.0 ? (double)n / (median * 1e6) : 0.0, max_err);
    free(x); free(result); free(times);
    return max_err <= 1e-4 ? 0 : 1;
}
