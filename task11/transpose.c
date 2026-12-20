/* 1. Транспонирование. ./transpose n → "n версия b мс L1/эл L2/эл LLC/эл" */
#include "common.h"

__attribute__((noinline))
void transpose_naive(float *dst, const float *src, int n) {
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
            dst[(size_t)j * n + i] = src[(size_t)i * n + j];
}

__attribute__((noinline))
void transpose_block(float *dst, const float *src, int n, int b) {
    for (int ii = 0; ii < n; ii += b)
        for (int jj = 0; jj < n; jj += b) {
            int ie = ii + b < n ? ii + b : n, je = jj + b < n ? jj + b : n;
            for (int i = ii; i < ie; i++)
                for (int j = jj; j < je; j++)
                    dst[(size_t)j * n + i] = src[(size_t)i * n + j];
        }
}

/* кусок h x w; делим длинную сторону пополам, шаг строки всегда n */
static void rec(float *dst, const float *src, int n, int h, int w) {
    if (h <= 16 && w <= 16) {
        for (int i = 0; i < h; i++)
            for (int j = 0; j < w; j++)
                dst[(size_t)j * n + i] = src[(size_t)i * n + j];
    } else if (h >= w) {
        int m = h / 2;
        rec(dst, src, n, m, w);
        rec(dst + m, src + (size_t)m * n, n, h - m, w);
    } else {
        int m = w / 2;
        rec(dst, src, n, h, m);
        rec(dst + (size_t)m * n, src + m, n, h, w - m);
    }
}
__attribute__((noinline))
void transpose_rec(float *dst, const float *src, int n) { rec(dst, src, n, n, n); }

static void check(const float *dst, const float *src, int n, const char *who) {
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
            if (dst[(size_t)j * n + i] != src[(size_t)i * n + j]) { printf("ОШИБКА %s\n", who); exit(1); }
}

int main(int argc, char **argv) {
    int n = argc > 1 ? atoi(argv[1]) : 4096;
    size_t N = (size_t)n * n, bytes = (N * sizeof(float) + 63) & ~(size_t)63;
    float *src = aligned_alloc(64, bytes), *dst = aligned_alloc(64, bytes);
    for (size_t i = 0; i < N; i++) src[i] = (float)(i & 0xffffff);
    double t, c[NCNT];
    cnt_open();
#define ROW(NAME, B, CALL) do {                                                     \
        memset(dst, 0, bytes); BENCH(t, c, CALL); check(dst, src, n, NAME);         \
        printf("%d %s %d %.1f %.3f %.3f %.3f\n", n, NAME, B, t * 1e3, c[L1M] / N, c[L2M] / N, c[LLCM] / N); \
    } while (0)
    ROW("naive", 0, transpose_naive(dst, src, n));
    static const int bs[] = {4, 8, 12, 16, 23, 32, 48, 64, 100, 128, 256, 320, 512, 1024};
    for (unsigned q = 0; q < sizeof bs / sizeof *bs; q++)
        ROW("block", bs[q], transpose_block(dst, src, n, bs[q]));
    ROW("rec", 16, transpose_rec(dst, src, n));
    return 0;
}
