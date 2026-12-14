/* pointer chasing на 2^e байт, m независимых цепочек; ./chase e huge(0/1)
   → "huge m нс/обращение такты/обращение AnonHugePages_kB" для m = 1..32 */
#define _DEFAULT_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include "freq.h"

static uint64_t st = 88172645463325252ull;
static uint64_t rng(void) { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st; }

static long huge_kb(void) {
    char l[256]; long kb = -1;
    FILE *f = fopen("/proc/self/smaps_rollup", "r");
    while (f && fgets(l, sizeof l, f)) if (!strncmp(l, "AnonHugePages:", 14)) kb = atol(l + 14);
    if (f) fclose(f);
    return kb;
}

int main(int argc, char **argv) {
    int e = argc > 1 ? atoi(argv[1]) : 30, huge = argc > 2 ? atoi(argv[2]) : 0;
    size_t bytes = (size_t)1 << e, n = bytes / sizeof(size_t);
    size_t *p = aligned_alloc(1 << 21, bytes);
    if (!p) return 1;
    madvise(p, bytes, huge ? MADV_HUGEPAGE : MADV_NOHUGEPAGE);
    for (size_t i = 0; i < n; i++) p[i] = i;
    for (size_t i = n - 1; i > 0; i--) {                       /* Саттоло */
        size_t j = (size_t)(rng() % i), t = p[i]; p[i] = p[j]; p[j] = t;
    }
    long kb = huge_kb();
    double f = ghz();
    volatile size_t sink = 0;
    for (int m = 1; m <= 32; m *= 2) {
        size_t idx[32];
        for (int j = 0; j < m; j++) idx[j] = (size_t)j * (n / m);  /* разные точки одного цикла */
        long steps = 4000000 / m;
        double best = 1e30;
        for (int r = 0; r < 3; r++) {
            double t0 = now();
            for (long s = 0; s < steps; s++)
                for (int j = 0; j < m; j++) idx[j] = p[idx[j]];
            double t = now() - t0;
            if (t < best) best = t;
        }
        for (int j = 0; j < m; j++) sink ^= idx[j];
        double ns = best * 1e9 / ((double)steps * m);
        printf("%d %d %.2f %.1f %ld\n", huge, m, ns, ns * f, kb);
    }
    return 0;
}
