#define _POSIX_C_SOURCE 200809L
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

extern float sum_f32_scalar(const float *a, size_t n);
extern float sum_f32_avx2(const float *a, size_t n);
extern uint32_t sum_u32_scalar(const uint32_t *a, size_t n);
extern uint32_t sum_u32_avx2(const uint32_t *a, size_t n);
extern int32_t argmin_i32_scalar(const int32_t *a, size_t n);
extern int32_t argmin_i32_avx2(const int32_t *a, size_t n);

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

static double median_of(double *t, int n) {
    qsort(t, (size_t)n, sizeof(double), cmp_double);
    return (n % 2) ? t[n / 2] : 0.5 * (t[n / 2 - 1] + t[n / 2]);
}

typedef float (*sumf_fn)(const float *, size_t);
typedef uint32_t (*sumu_fn)(const uint32_t *, size_t);
typedef int32_t (*argmin_fn)(const int32_t *, size_t);

static double measure_f32(sumf_fn fn, const float *a, size_t n, int reps, float *res) {
    double *t = malloc((size_t)reps * sizeof(double));
    float r = 0.0f;
    for (int k = 0; k < reps; k++) {
        double t0 = now();
        r = fn(a, n);
        t[k] = now() - t0;
    }
    *res = r;
    double m = median_of(t, reps);
    free(t);
    return m;
}

static double measure_u32(sumu_fn fn, const uint32_t *a, size_t n, int reps, uint32_t *res) {
    double *t = malloc((size_t)reps * sizeof(double));
    uint32_t r = 0;
    for (int k = 0; k < reps; k++) {
        double t0 = now();
        r = fn(a, n);
        t[k] = now() - t0;
    }
    *res = r;
    double m = median_of(t, reps);
    free(t);
    return m;
}

static double measure_argmin(argmin_fn fn, const int32_t *a, size_t n, int reps,
                             int32_t *res) {
    double *t = malloc((size_t)reps * sizeof(double));
    int32_t r = -1;
    for (int k = 0; k < reps; k++) {
        double t0 = now();
        r = fn(a, n);
        t[k] = now() - t0;
    }
    *res = r;
    double m = median_of(t, reps);
    free(t);
    return m;
}

int main(int argc, char **argv) {
    size_t n = argc > 1 ? (size_t)strtoull(argv[1], NULL, 10) : (1u << 20);
    const int reps = argc > 2 ? atoi(argv[2]) : 5;
    if (n == 0 || reps < 1) return 2;

    float *af = malloc(n * sizeof(float));
    uint32_t *au = malloc(n * sizeof(uint32_t));
    int32_t *ai = malloc(n * sizeof(int32_t));
    if (!af || !au || !ai) return 2;

    uint32_t state = 2463534242u;
    for (size_t i = 0; i < n; i++) {
        uint32_t r = xorshift32(&state);
        af[i] = ((float)(r & 0xFFFFu) / 32767.5f) - 1.0f;
        au[i] = r;
        ai[i] = (int32_t)(r >> 8) - (1 << 23);
    }

    float sf = 0, saf = 0;
    uint32_t su = 0, sau = 0;
    int32_t im = -1, ima = -1;
    double tf_s = measure_f32(sum_f32_scalar, af, n, reps, &sf);
    double tf_a = measure_f32(sum_f32_avx2, af, n, reps, &saf);
    double tu_s = measure_u32(sum_u32_scalar, au, n, reps, &su);
    double tu_a = measure_u32(sum_u32_avx2, au, n, reps, &sau);
    double ti_s = measure_argmin(argmin_i32_scalar, ai, n, reps, &im);
    double ti_a = measure_argmin(argmin_i32_avx2, ai, n, reps, &ima);

    double float_err = fabs((double)sf - (double)saf);
    int ok_f = float_err <= 1e-4 * (1.0 + fabs((double)sf));
    int ok_u = su == sau;
    int ok_i = (im == ima);
    printf("n=%zu reps=%d\n", n, reps);
    printf("sum_f32:   scalar=%.6f s  avx2=%.6f s  values=%.6f / %.6f  %s\n",
           tf_s, tf_a, sf, saf, ok_f ? "PASS" : "FAIL");
    printf("sum_u32:   scalar=%.6f s  avx2=%.6f s  values=%u / %u  %s\n",
           tu_s, tu_a, su, sau, ok_u ? "PASS" : "FAIL");
    printf("argmin:    scalar=%.6f s  avx2=%.6f s  index=%d / %d  %s\n",
           ti_s, ti_a, im, ima, ok_i ? "PASS" : "FAIL");
    printf("Note: ускорение зависит от размера массива и кэша.\n");

    free(af); free(au); free(ai);
    return (ok_f && ok_u && ok_i) ? 0 : 1;
}
