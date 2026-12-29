#include <immintrin.h>
#include <omp.h>

static inline float sin1(float x, int terms) {
    float v = x, t = x, q = -x * x;
    for (int k = 1; k <= terms; k++) {
        t *= q / (float)(2 * k * (2 * k + 1));
        v += t;
    }
    return v;
}

void sinx_scalar(int n, int terms, const float *x, float *result) {
    for (int i = 0; i < n; i++) result[i] = sin1(x[i], terms);
}

void sinx_simd(int n, int terms, const float *x, float *result) {
    if (terms < 1) return sinx_scalar(n, terms, x, result);
#pragma omp simd
    for (int i = 0; i < n; i++) {
        float v = x[i], t = v, q = -v * v;
        int k = 1;
        do {
            t *= q / (float)(2 * k * (2 * k + 1));
            v += t;
        } while (++k <= terms);
        result[i] = v;
    }
}

void sinx_avx2(int n, int terms, const float *x, float *result) {
    int i = 0;
    for (; i + 8 <= n; i += 8) {
        __m256 v = _mm256_loadu_ps(x + i), t = v;
        __m256 q = _mm256_fnmadd_ps(v, v, _mm256_setzero_ps());
        for (int k = 1; k <= terms; k++) {
            t = _mm256_mul_ps(t, _mm256_div_ps(q, _mm256_set1_ps((float)(2 * k * (2 * k + 1)))));
            v = _mm256_add_ps(v, t);
        }
        _mm256_storeu_ps(result + i, v);
    }
    for (; i < n; i++) result[i] = sin1(x[i], terms);
}

void sinx_horner(int n, int terms, const float *x, float *result) {
    float c[terms + 1];
    double f = 1;
    c[0] = 1;
    for (int k = 1; k <= terms; k++) c[k] = (float)(f /= -(2.0 * k * (2 * k + 1)));
    int i = 0;
    for (; i + 8 <= n; i += 8) {
        __m256 v = _mm256_loadu_ps(x + i), q = _mm256_mul_ps(v, v), s = _mm256_set1_ps(c[terms]);
        for (int k = terms - 1; k >= 0; k--) s = _mm256_fmadd_ps(s, q, _mm256_set1_ps(c[k]));
        _mm256_storeu_ps(result + i, _mm256_mul_ps(s, v));
    }
    for (; i < n; i++) result[i] = sin1(x[i], terms);
}

void sinx_omp(int n, int terms, const float *x, float *result) {
#pragma omp parallel for schedule(static)
    for (int i = 0; i < n; i++) result[i] = sin1(x[i], terms);
}

typedef void fn(int, int, const float *, float *);
static void split(fn *f, int n, int terms, const float *x, float *result) {
#pragma omp parallel
    {
        long p = omp_get_num_threads(), t = omp_get_thread_num(), m = n / 8;
        int a = (int)(m * t / p * 8), b = t + 1 == p ? n : (int)(m * (t + 1) / p * 8);
        f(b - a, terms, x + a, result + a);
    }
}

void sinx_omp_avx2(int n, int terms, const float *x, float *result) { split(sinx_avx2, n, terms, x, result); }
void sinx_omp_horner(int n, int terms, const float *x, float *result) { split(sinx_horner, n, terms, x, result); }
