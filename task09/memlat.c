/* из задания + размер 2^e с дробным e, шаги на ~0.3 с, такты через freq.h */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include "freq.h"

static uint64_t rng_state = 88172645463325252ull;
static uint64_t rng(void) {
    rng_state ^= rng_state << 13;
    rng_state ^= rng_state >> 7;
    rng_state ^= rng_state << 17;
    return rng_state;
}

int main(int argc, char **argv) {
    double e = argc > 1 ? atof(argv[1]) : 20;
    size_t n = (size_t)(pow(2, e) / sizeof(size_t));
    size_t *p = malloc(n * sizeof *p);
    if (!p) return 1;
    for (size_t i = 0; i < n; i++) p[i] = i;
    for (size_t i = n - 1; i > 0; i--) {          /* Саттоло: один цикл */
        size_t j = (size_t)(rng() % i);
        size_t t = p[i]; p[i] = p[j]; p[j] = t;
    }
    volatile size_t sink = 0;
    size_t i = 0;
    for (size_t k = 0; k < n; k++) i = p[i];      /* прогрев */
    sink ^= i;

    long steps = 100000;                          /* калибровка на ~0.3 с */
    double t0 = now();
    for (long k = 0; k < steps; k++) i = p[i];
    steps = (long)(0.3 / ((now() - t0) / steps));
    sink ^= i;

    double best = 1e30;
    for (int r = 0; r < 3; r++) {
        i = 0;
        t0 = now();
        for (long k = 0; k < steps; k++) i = p[i];
        double t = now() - t0;
        if (t < best) best = t;
        sink ^= i;
    }
    double ns = best * 1e9 / steps, f = ghz();
    printf("%.2f %zu %.3f %.1f %.2f\n", e, n * sizeof *p, ns, ns * f, f);
    free(p);
    return 0;
}
