#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

extern void sinx_foreach(int n, int terms, const float x[], float result[]);
extern void sinx_interleaved(int n, int terms, const float x[], float result[]);
extern void sinx_blocked(int n, int terms, const float x[], float result[]);

int main(int argc, char **argv) {
    int n = 1 << 20, terms = 10, iters = 7;
    const char *mode = argc > 1 ? argv[1] : "foreach";
    if (argc > 2) n = atoi(argv[2]);
    if (argc > 3) terms = atoi(argv[3]);

    float *x = malloc((size_t)n * sizeof(float));
    float *res = malloc((size_t)n * sizeof(float));
    if (!x || !res) return 2;
    unsigned state = 2463534242u;
    for (int i = 0; i < n; i++) {
        state ^= state << 13; state ^= state >> 17; state ^= state << 5;
        x[i] = ((float)(state & 0xFFFFu) / 32767.5f) - 1.0f;
    }

    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int r = 0; r < iters; r++) {
        if (!strcmp(mode, "foreach")) sinx_foreach(n, terms, x, res);
        else if (!strcmp(mode, "interleaved")) sinx_interleaved(n, terms, x, res);
        else sinx_blocked(n, terms, x, res);
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double elapsed = (double)(t1.tv_sec - t0.tv_sec) + (double)(t1.tv_nsec - t0.tv_nsec) * 1e-9;
    double mean = elapsed / iters;

    double max_err = 0.0;
    for (int i = 0; i < n; i++) {
        double e = fabs((double)res[i] - sin((double)x[i]));
        if (e > max_err) max_err = e;
    }
    printf("mode=%s n=%d terms=%d mean=%.6f s melems=%.2f max_abs_err=%.3e\n",
           mode, n, terms, mean, mean > 0 ? n / (mean * 1e6) : 0.0, max_err);
    free(x); free(res);
    return max_err <= 1e-4 ? 0 : 1;
}
