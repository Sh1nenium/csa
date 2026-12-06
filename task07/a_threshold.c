/* A. сумма элементов < P: if (jcc) / тернарный / умножение / всё подряд */
#include "common.h"

long sum_if(const int *a, size_t n, int p);               /* branchy.c */

__attribute__((noinline)) long sum_if_o2(const int *a, size_t n, int p) {
    long s = 0;                     /* тот же if, но обычный -O2 */
    for (size_t i = 0; i < n; i++)
        if (a[i] < p) s += a[i];
    return s;
}
__attribute__((noinline)) long sum_tern(const int *a, size_t n, int p) {
    long s = 0;
    for (size_t i = 0; i < n; i++) s += a[i] < p ? a[i] : 0;
    return s;
}
__attribute__((noinline)) long sum_mul(const int *a, size_t n, int p) {
    long s = 0;
    for (size_t i = 0; i < n; i++) s += (a[i] < p) * a[i];
    return s;
}
__attribute__((noinline)) long sum_all(const int *a, size_t n, int p) {
    (void)p;
    long s = 0;
    for (size_t i = 0; i < n; i++) s += a[i];
    return s;
}

static int cmp_i(const void *a, const void *b) { return *(const int *)a - *(const int *)b; }

typedef long (*fn)(const int *, size_t, int);

int main(int argc, char **argv) {
    pf_open();
    size_t N = 1000000;
    int *rnd_a = malloc(N * sizeof *rnd_a), *srt = malloc(N * sizeof *srt);
    for (size_t i = 0; i < N; i++) rnd_a[i] = (int)(rnd() % 100);
    memcpy(srt, rnd_a, N * sizeof *srt);
    qsort(srt, N, sizeof *srt, cmp_i);

    if (argc > 1) {                 /* режим для perf stat: ./a_threshold P */
        int p = atoi(argv[1]);
        for (int r = 0; r < 20; r++) sink = sum_if(rnd_a, N, p);
        return 0;
    }

    struct { const char *name; fn f; } v[] = {
        {"if_jcc", sum_if}, {"if_O2", sum_if_o2}, {"tern", sum_tern},
        {"mul", sum_mul}, {"all", sum_all},
    };
    printf("order,n,P,version,ns_per_el,miss_per_el\n");
    for (int o = 0; o < 2; o++) {
        const int *a = o ? srt : rnd_a;
        for (int p = 0; p <= 100; p += 5)
            for (int k = 0; k < 5; k++) {
                double ns, miss;
                BENCH(N, sink = v[k].f(a, N, p), ns, miss);
                printf("%s,%zu,%d,%s,%.4f,%.4f\n", o ? "sorted" : "random", N, p, v[k].name, ns, miss);
            }
    }
    /* маленький массив: 1000 элементов, 1000 повторов - предсказатель может выучить */
    size_t n = 1000;
    for (int p = 0; p <= 100; p += 5) {
        double ns, miss;
        BENCH(n * 1000, for (int r = 0; r < 1000; r++) sink = sum_if(rnd_a, n, p), ns, miss);
        printf("random,%zu,%d,if_jcc,%.4f,%.4f\n", n, p, ns, miss);
    }
    return 0;
}
