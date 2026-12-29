#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

extern size_t count_lt_scalar(const int32_t *a, size_t n, int32_t x);
extern size_t count_lt_avx2(const int32_t *a, size_t n, int32_t x);
extern size_t compress_lt_scalar(const int32_t *a, size_t n, int32_t x, int32_t *out);
extern size_t compress_lt_avx2(const int32_t *a, size_t n, int32_t x, int32_t *out);
extern int32_t argmin_scalar(const int32_t *a, size_t n);
extern int32_t argmin_avx2(const int32_t *a, size_t n);

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec + (double)ts.tv_nsec * 1e-9;
}

static int cmp_double(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

static double median(double *v, int n) {
    qsort(v, (size_t)n, sizeof(double), cmp_double);
    return (n % 2) ? v[n / 2] : 0.5 * (v[n / 2 - 1] + v[n / 2]);
}

static uint32_t xorshift32(uint32_t *state) {
    uint32_t x = *state;
    x ^= x << 13; x ^= x >> 17; x ^= x << 5;
    return *state = x;
}

typedef size_t (*count_fn)(const int32_t *, size_t, int32_t);
typedef size_t (*compress_fn)(const int32_t *, size_t, int32_t, int32_t *);
typedef int32_t (*argmin_fn)(const int32_t *, size_t);

static double time_count(count_fn fn, const int32_t *a, size_t n, int32_t x,
                         int reps, size_t *result) {
    double *t = malloc((size_t)reps * sizeof(double));
    size_t r = 0;
    for (int k = 0; k < reps; k++) {
        double t0 = now();
        r = fn(a, n, x);
        t[k] = now() - t0;
    }
    *result = r;
    double m = median(t, reps);
    free(t);
    return m;
}

static double time_compress(compress_fn fn, const int32_t *a, size_t n, int32_t x,
                            int32_t *out, int reps, size_t *result) {
    double *t = malloc((size_t)reps * sizeof(double));
    size_t r = 0;
    for (int k = 0; k < reps; k++) {
        double t0 = now();
        r = fn(a, n, x, out);
        t[k] = now() - t0;
    }
    *result = r;
    double m = median(t, reps);
    free(t);
    return m;
}

static double time_argmin(argmin_fn fn, const int32_t *a, size_t n, int reps,
                          int32_t *result) {
    double *t = malloc((size_t)reps * sizeof(double));
    int32_t r = -1;
    for (int k = 0; k < reps; k++) {
        double t0 = now();
        r = fn(a, n);
        t[k] = now() - t0;
    }
    *result = r;
    double m = median(t, reps);
    free(t);
    return m;
}

int main(int argc, char **argv) {
    size_t n = argc > 1 ? (size_t)strtoull(argv[1], NULL, 10) : (1u << 20);
    int reps = argc > 2 ? atoi(argv[2]) : 5;
    if (n == 0 || reps < 1) return 2;

    int32_t *a = malloc(n * sizeof(int32_t));
    int32_t *out_s = malloc(n * sizeof(int32_t));
    int32_t *out_a = malloc(n * sizeof(int32_t));
    if (!a || !out_s || !out_a) return 2;

    uint32_t state = 2463534242u;
    for (size_t i = 0; i < n; i++)
        a[i] = (int32_t)(xorshift32(&state) & 0x1FFFFFu) - 0x100000;

    const int32_t thresholds[] = {-2000000, 0, 2000000};
    int ok = 1;
    for (int t = 0; t < 3; t++) {
        int32_t x = thresholds[t];
        size_t cs = 0, ca = 0, zs = 0, za = 0;
        double tc_s = time_count(count_lt_scalar, a, n, x, reps, &cs);
        double tc_a = time_count(count_lt_avx2, a, n, x, reps, &ca);
        double tz_s = time_compress(compress_lt_scalar, a, n, x, out_s, reps, &zs);
        double tz_a = time_compress(compress_lt_avx2, a, n, x, out_a, reps, &za);

        int eq_count = (cs == ca);
        int eq_compress = (zs == za) &&
            (zs == 0 || memcmp(out_s, out_a, zs * sizeof(int32_t)) == 0);
        ok = ok && eq_count && eq_compress;
        printf("x=%d count_lt: scalar=%.6f s avx2=%.6f s count=%zu/%zu %s\n",
               x, tc_s, tc_a, cs, ca, eq_count ? "PASS" : "FAIL");
        printf("x=%d compress: scalar=%.6f s avx2=%.6f s kept=%zu/%zu %s\n",
               x, tz_s, tz_a, zs, za, eq_compress ? "PASS" : "FAIL");
    }

    int32_t is = -1, ia = -1;
    double ta_s = time_argmin(argmin_scalar, a, n, reps, &is);
    double ta_a = time_argmin(argmin_avx2, a, n, reps, &ia);
    int eq_argmin = (is == ia);
    ok = ok && eq_argmin;
    printf("argmin: scalar=%.6f s avx2=%.6f s index=%d/%d %s\n",
           ta_s, ta_a, is, ia, eq_argmin ? "PASS" : "FAIL");
    if (!ok) printf("Some scalar/avx2 results differ - check correctness.\n");

    free(a); free(out_s); free(out_a);
    return ok ? 0 : 1;
}
