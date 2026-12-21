/* qsort / std::sort / radix на разных n; сеть на 16 против вставок */
#define REPS 3
#include "common.h"
#include <algorithm>

static uint64_t st = 88172645463325252ull;
static uint64_t rng() { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st; }

static int cmp_u32(const void *a, const void *b) {
    uint32_t x = *(const uint32_t *)a, y = *(const uint32_t *)b;
    return (x > y) - (x < y);
}

/* LSD radix: bits на проход; буферы меняем местами вместо memcpy */
static void radix(uint32_t *a, uint32_t *tmp, size_t n, int bits) {
    uint32_t *orig = a, mask = (1u << bits) - 1;
    static size_t pos[1 << 16];
    for (int shift = 0; shift < 32; shift += bits) {
        memset(pos, 0, sizeof(size_t) << bits);
        for (size_t i = 0; i < n; i++) pos[(a[i] >> shift) & mask]++;
        size_t s = 0;
        for (uint32_t b = 0; b <= mask; b++) { size_t c = pos[b]; pos[b] = s; s += c; }
        for (size_t i = 0; i < n; i++) tmp[pos[(a[i] >> shift) & mask]++] = a[i];
        std::swap(a, tmp);
    }
    if (a != orig) memcpy(orig, a, n * sizeof *a);
}

__attribute__((noinline)) static void net16(uint32_t *v) {
#define CAS(i, j) { uint32_t x = v[i], y = v[j]; v[i] = x < y ? x : y; v[j] = x < y ? y : x; }
#include "net16.h"
}
__attribute__((noinline)) static void insertion16(uint32_t *v) {
    for (int i = 1; i < 16; i++) {
        uint32_t x = v[i]; int j = i;
        while (j > 0 && v[j - 1] > x) { v[j] = v[j - 1]; j--; }
        v[j] = x;
    }
}

int main() {
    cnt_open();
    const size_t MAX = 100000000;
    uint32_t *src = (uint32_t *)malloc(MAX * 4), *a = (uint32_t *)malloc(MAX * 4), *tmp = (uint32_t *)malloc(MAX * 4);
    for (size_t i = 0; i < MAX; i++) src[i] = (uint32_t)(rng() >> 32);
    memset(tmp, 0, MAX * 4);

    puts("n sort ns_per_el branch_miss LLC_miss");
    for (size_t n = 100; n <= MAX; n *= 10) {
        size_t rep = n < 1000000 ? 1000000 / n : 1, tot = n * rep;         /* мелкие - пачкой кусков */
        auto run = [&](const char *name, auto f) {
            double best = 1e30, c[NCNT] = {0};
            for (int r = 0; r < (n == MAX ? 1 : 3); r++) {
                double c0[NCNT], c1[NCNT];
                memcpy(a, src, tot * 4);
                cnt_read(c0); double t0 = now();
                for (size_t k = 0; k < rep; k++) f(a + k * n);
                double t = now() - t0; cnt_read(c1);
                for (size_t k = 0; k < rep; k++)
                    if (!std::is_sorted(a + k * n, a + k * n + n)) { printf("ОШИБКА %s\n", name); exit(1); }
                if (t < best) { best = t; for (int q = 0; q < NCNT; q++) c[q] = c1[q] - c0[q]; }
            }
            printf("%zu %s %.2f %.2f %.3f\n", n, name, best * 1e9 / tot, c[BRM] / tot, c[LLCM] / tot);
            fflush(stdout);
        };
        run("qsort", [&](uint32_t *p) { qsort(p, n, 4, cmp_u32); });
        run("std::sort", [&](uint32_t *p) { std::sort(p, p + n); });
        run("radix8", [&](uint32_t *p) { radix(p, tmp, n, 8); });          /* 4 прохода */
        run("radix16", [&](uint32_t *p) { radix(p, tmp, n, 16); });        /* 2 прохода */
    }

    /* принцип 0-1: сеть верна, если сортирует все 2^16 входов из 0 и 1 */
    for (unsigned m = 0; m < 65536; m++) {
        uint32_t v[16];
        for (int i = 0; i < 16; i++) v[i] = (m >> i) & 1;
        net16(v);
        if (!std::is_sorted(v, v + 16)) { puts("ОШИБКА net16"); return 1; }
    }
    puts("## 16 элементов: нс на массив, промахов ветвлений на массив");
    const size_t B = 1000000;
    auto small = [&](const char *name, void (*f)(uint32_t *), bool sorted) {
        double best = 1e30, br = 0;
        for (int r = 0; r < 5; r++) {
            memcpy(a, src, B * 64);
            if (sorted) for (size_t k = 0; k < B; k++) std::sort(a + k * 16, a + k * 16 + 16);
            double c0[NCNT], c1[NCNT];
            cnt_read(c0); double t0 = now();
            for (size_t k = 0; k < B; k++) f(a + k * 16);
            double t = now() - t0; cnt_read(c1);
            if (t < best) { best = t; br = c1[BRM] - c0[BRM]; }
        }
        printf("%s %s %.1f %.2f\n", name, sorted ? "отсортированные" : "случайные", best * 1e9 / B, br / B);
    };
    for (int s = 0; s < 2; s++) { small("сеть", net16, s); small("вставки", insertion16, s); }
}
