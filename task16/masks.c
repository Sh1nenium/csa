#include <immintrin.h>
#include <stddef.h>
#include <stdint.h>

#define LOAD(p) _mm256_loadu_si256((const __m256i *)(p))
#define MASK(v) ((unsigned)_mm256_movemask_ps(_mm256_castsi256_ps(v)))

size_t count_lt_scalar(const int32_t *a, size_t n, int32_t x) {
    size_t c = 0;
    for (size_t i = 0; i < n; i++) c += a[i] < x;
    return c;
}

size_t count_lt_avx2(const int32_t *a, size_t n, int32_t x) {
    __m256i vx = _mm256_set1_epi32(x);
    size_t c = 0, i = 0;
    for (; i + 32 <= n; i += 32) {
        __m256i p = _mm256_packs_epi32(_mm256_cmpgt_epi32(vx, LOAD(a + i)), _mm256_cmpgt_epi32(vx, LOAD(a + i + 8)));
        __m256i q = _mm256_packs_epi32(_mm256_cmpgt_epi32(vx, LOAD(a + i + 16)), _mm256_cmpgt_epi32(vx, LOAD(a + i + 24)));
        c += (size_t)__builtin_popcount((unsigned)_mm256_movemask_epi8(_mm256_packs_epi16(p, q)));
    }
    for (; i + 8 <= n; i += 8) c += (size_t)__builtin_popcount(MASK(_mm256_cmpgt_epi32(vx, LOAD(a + i))));
    for (; i < n; i++) c += a[i] < x;
    return c;
}

size_t compress_lt_scalar(const int32_t *a, size_t n, int32_t x, int32_t *out) {
    size_t k = 0;
    for (size_t i = 0; i < n; i++)
        if (a[i] < x) out[k++] = a[i];
    return k;
}

size_t compress_lt_branchless(const int32_t *a, size_t n, int32_t x, int32_t *out) {
    size_t k = 0;
    for (size_t i = 0; i < n; i++) {
        out[k] = a[i];
        k += a[i] < x;
    }
    return k;
}

size_t compress_lt_bits(const int32_t *a, size_t n, int32_t x, int32_t *out) {
    __m256i vx = _mm256_set1_epi32(x);
    size_t k = 0, i = 0;
    for (; i + 8 <= n; i += 8)
        for (unsigned m = MASK(_mm256_cmpgt_epi32(vx, LOAD(a + i))); m; m &= m - 1)
            out[k++] = a[i + (size_t)__builtin_ctz(m)];
    for (; i < n; i++)
        if (a[i] < x) out[k++] = a[i];
    return k;
}

size_t compress_lt_avx2(const int32_t *a, size_t n, int32_t x, int32_t *out) {
    __m256i vx = _mm256_set1_epi32(x);
    size_t k = 0, i = 0;
    for (; i + 8 <= n; i += 8) {
        __m256i v = LOAD(a + i);
        unsigned m = MASK(_mm256_cmpgt_epi32(vx, v));
        uint64_t bytes = _pdep_u64(m, 0x0101010101010101) * 0xff;
        __m128i idx = _mm_cvtsi64_si128((long long)_pext_u64(0x0706050403020100, bytes));
        _mm256_storeu_si256((__m256i *)(out + k), _mm256_permutevar8x32_epi32(v, _mm256_cvtepu8_epi32(idx)));
        k += (size_t)__builtin_popcount(m);
    }
    for (; i < n; i++)
        if (a[i] < x) out[k++] = a[i];
    return k;
}

int32_t argmin_scalar(const int32_t *a, size_t n) {
    if (!n) return -1;
    size_t m = 0;
    for (size_t i = 1; i < n; i++)
        if (a[i] < a[m]) m = i;
    return (int32_t)m;
}

int32_t argmin_avx2(const int32_t *a, size_t n) {
    if (!n) return -1;
    __m256i best = _mm256_set1_epi32(a[0]), at = _mm256_setzero_si256();
    __m256i idx = _mm256_setr_epi32(0, 1, 2, 3, 4, 5, 6, 7), step = _mm256_set1_epi32(8);
    size_t i = 0;
    for (; i + 8 <= n; i += 8) {
        __m256i v = LOAD(a + i), lt = _mm256_cmpgt_epi32(best, v);
        best = _mm256_blendv_epi8(best, v, lt);
        at = _mm256_blendv_epi8(at, idx, lt);
        idx = _mm256_add_epi32(idx, step);
    }
    int32_t b[8], p[8], m = a[0], r = 0;
    _mm256_storeu_si256((__m256i *)b, best);
    _mm256_storeu_si256((__m256i *)p, at);
    for (int j = 0; j < 8; j++)
        if (b[j] < m || (b[j] == m && p[j] < r)) m = b[j], r = p[j];
    for (; i < n; i++)
        if (a[i] < m) m = a[i], r = (int32_t)i;
    return r;
}

#ifdef __AVX512F__
size_t count_lt_avx512(const int32_t *a, size_t n, int32_t x) {
    __m512i vx = _mm512_set1_epi32(x);
    size_t c = 0;
    for (size_t i = 0; i < n; i += 16) {
        __mmask16 t = n - i < 16 ? (__mmask16)((1u << (n - i)) - 1) : (__mmask16)0xffff;
        c += (size_t)__builtin_popcount(_mm512_mask_cmplt_epi32_mask(t, _mm512_maskz_loadu_epi32(t, a + i), vx));
    }
    return c;
}

size_t compress_lt_avx512(const int32_t *a, size_t n, int32_t x, int32_t *out) {
    __m512i vx = _mm512_set1_epi32(x);
    size_t k = 0;
    for (size_t i = 0; i < n; i += 16) {
        __mmask16 t = n - i < 16 ? (__mmask16)((1u << (n - i)) - 1) : (__mmask16)0xffff;
        __m512i v = _mm512_maskz_loadu_epi32(t, a + i);
        __mmask16 m = _mm512_mask_cmplt_epi32_mask(t, v, vx);
        _mm512_mask_compressstoreu_epi32(out + k, m, v);
        k += (size_t)__builtin_popcount(m);
    }
    return k;
}
#endif
