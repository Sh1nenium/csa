#include <immintrin.h>
#include <stddef.h>
#include <stdint.h>

float sum_f32_scalar(const float *a, size_t n) {
    float s = 0;
    for (size_t i = 0; i < n; i++) s += a[i];
    return s;
}

uint32_t sum_u32_scalar(const uint32_t *a, size_t n) {
    uint32_t s = 0;
    for (size_t i = 0; i < n; i++) s += a[i];
    return s;
}

int32_t argmin_i32_scalar(const int32_t *a, size_t n) {
    if (!n) return -1;
    size_t m = 0;
    for (size_t i = 1; i < n; i++)
        if (a[i] < a[m]) m = i;
    return (int32_t)m;
}

static float hsum(__m256 v) {
    __m128 x = _mm_add_ps(_mm256_castps256_ps128(v), _mm256_extractf128_ps(v, 1));
    x = _mm_add_ps(x, _mm_movehl_ps(x, x));
    return _mm_cvtss_f32(_mm_add_ss(x, _mm_movehdup_ps(x)));
}

static inline __attribute__((always_inline)) float sum_k(const float *a, size_t n, size_t k) {
    __m256 s[8];
    for (size_t j = 0; j < k; j++) s[j] = _mm256_setzero_ps();
    size_t i = 0;
    for (; i + 8 * k <= n; i += 8 * k)
#pragma GCC unroll 8
        for (size_t j = 0; j < k; j++) s[j] = _mm256_add_ps(s[j], _mm256_loadu_ps(a + i + 8 * j));
    for (; i + 8 <= n; i += 8) s[0] = _mm256_add_ps(s[0], _mm256_loadu_ps(a + i));
    for (size_t j = 1; j < k; j++) s[0] = _mm256_add_ps(s[0], s[j]);
    float r = hsum(s[0]);
    for (; i < n; i++) r += a[i];
    return r;
}

float sum_f32_x1(const float *a, size_t n) { return sum_k(a, n, 1); }
float sum_f32_x2(const float *a, size_t n) { return sum_k(a, n, 2); }
float sum_f32_x4(const float *a, size_t n) { return sum_k(a, n, 4); }
float sum_f32_avx2(const float *a, size_t n) { return sum_k(a, n, 8); }

uint32_t sum_u32_avx2(const uint32_t *a, size_t n) {
    __m256i s[4] = {0};
    size_t i = 0;
    for (; i + 32 <= n; i += 32)
#pragma GCC unroll 4
        for (size_t j = 0; j < 4; j++)
            s[j] = _mm256_add_epi32(s[j], _mm256_loadu_si256((const __m256i *)(a + i + 8 * j)));
    for (; i + 8 <= n; i += 8)
        s[0] = _mm256_add_epi32(s[0], _mm256_loadu_si256((const __m256i *)(a + i)));
    __m256i v = _mm256_add_epi32(_mm256_add_epi32(s[0], s[1]), _mm256_add_epi32(s[2], s[3]));
    uint32_t t[8], r = 0;
    _mm256_storeu_si256((__m256i *)t, v);
    for (int j = 0; j < 8; j++) r += t[j];
    for (; i < n; i++) r += a[i];
    return r;
}

static int32_t hmin(__m256i v) {
    __m128i x = _mm_min_epi32(_mm256_castsi256_si128(v), _mm256_extracti128_si256(v, 1));
    x = _mm_min_epi32(x, _mm_shuffle_epi32(x, 0x4e));
    return _mm_cvtsi128_si32(_mm_min_epi32(x, _mm_shuffle_epi32(x, 0xb1)));
}

int32_t argmin_i32_avx2(const int32_t *a, size_t n) {
    if (!n) return -1;
    int32_t best = a[0];
    size_t at = 0, i = 0;
    while (i + 8 <= n) {
        size_t e = i + (n - i < 1024 ? (n - i) & ~(size_t)7 : 1024), p = i;
        __m256i m[4];
        for (int j = 0; j < 4; j++) m[j] = _mm256_set1_epi32(best);
        for (; p + 32 <= e; p += 32)
#pragma GCC unroll 4
            for (size_t j = 0; j < 4; j++)
                m[j] = _mm256_min_epi32(m[j], _mm256_loadu_si256((const __m256i *)(a + p + 8 * j)));
        for (; p < e; p += 8)
            m[0] = _mm256_min_epi32(m[0], _mm256_loadu_si256((const __m256i *)(a + p)));
        int32_t v = hmin(_mm256_min_epi32(_mm256_min_epi32(m[0], m[1]), _mm256_min_epi32(m[2], m[3])));
        if (v < best) best = v, at = i;
        i = e;
    }
    for (; i < n; i++)
        if (a[i] < best) best = a[i], at = i;
    __m256i b = _mm256_set1_epi32(best);
    for (; at + 8 <= n; at += 8) {
        __m256i q = _mm256_cmpeq_epi32(b, _mm256_loadu_si256((const __m256i *)(a + at)));
        unsigned k = (unsigned)_mm256_movemask_ps(_mm256_castsi256_ps(q));
        if (k) return (int32_t)(at + (size_t)__builtin_ctz(k));
    }
    while (a[at] != best) at++;
    return (int32_t)at;
}
