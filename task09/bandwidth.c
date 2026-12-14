/* из задания, размер 2^e; + чтение u64 и memset. Повторы на ~0.2 с, лучший */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "freq.h"

static size_t B;
static uint8_t *a;
static volatile uint64_t sink;

static void read_u8(void) {                       /* как в задании */
    uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    for (size_t i = 0; i + 3 < B; i += 4) {
        s0 += a[i]; s1 += a[i+1]; s2 += a[i+2]; s3 += a[i+3];
    }
    sink ^= s0 ^ s1 ^ s2 ^ s3;
}
static void read_u64(void) {
    const uint64_t *q = (const uint64_t *)a;
    uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    for (size_t i = 0; i + 3 < B / 8; i += 4) {
        s0 += q[i]; s1 += q[i+1]; s2 += q[i+2]; s3 += q[i+3];
    }
    sink ^= s0 ^ s1 ^ s2 ^ s3;
}
static void write_u8(void) {                      /* как в задании */
    for (size_t i = 0; i < B; i++) a[i] = (uint8_t)i;
    sink ^= a[0];
}
static void write_memset(void) { memset(a, (int)sink, B); sink ^= a[B - 1]; }

static double bench(void (*f)(void)) {
    f();
    double t0 = now(); f();
    int reps = (int)(0.2 / (now() - t0)) + 1;
    if (reps > 2000) reps = 2000;
    double best = 1e30;
    for (int r = 0; r < reps; r++) {
        t0 = now(); f();
        double t = now() - t0;
        if (t < best) best = t;
    }
    return (double)B / best / 1e9;
}

int main(int argc, char **argv) {
    double e = argc > 1 ? atof(argv[1]) : 28;
    B = (size_t)pow(2, e) & ~(size_t)63;
    a = aligned_alloc(64, B);
    if (!a) return 1;
    memset(a, 1, B);
    double r8 = bench(read_u8), r64 = bench(read_u64), w8 = bench(write_u8), ws = bench(write_memset);
    printf("%.2f %zu %.2f %.2f %.2f %.2f\n", e, B, r8, r64, w8, ws);
    free(a);
    return 0;
}
