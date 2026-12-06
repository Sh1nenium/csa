/* D. lower_bound: обычный (jcc) / branchless (cmov) / branchless + prefetch */
#include "common.h"

size_t lb_branchy(const int *a, size_t n, int x);   /* branchy.c */

__attribute__((noinline)) size_t lb_cmov(const int *a, size_t n, int x) {
    const int *base = a;
    size_t len = n;
    while (len > 1) {
        size_t half = len / 2;
        base += (size_t)(base[half - 1] < x) * half;   /* ?: gcc собрал в jge - см. lb_tern */
        len -= half;
    }
    return (size_t)(base - a) + (*base < x);
}

__attribute__((noinline)) size_t lb_tern(const int *a, size_t n, int x) {
    const int *base = a;                           /* тот же алгоритм через ?: */
    size_t len = n;
    while (len > 1) {
        size_t half = len / 2;
        base = base[half - 1] < x ? base + half : base;
        len -= half;
    }
    return (size_t)(base - a) + (*base < x);
}

__attribute__((noinline)) size_t lb_prefetch(const int *a, size_t n, int x) {
    const int *base = a;
    size_t len = n;
    while (len > 1) {
        size_t half = len / 2;
        size_t nh = (len - half) / 2;              /* half на следующем шаге */
        if (nh > 0) {                              /* обе возможные следующие точки, внутри [base, base+len) */
            __builtin_prefetch(&base[nh - 1]);
            __builtin_prefetch(&base[half + nh - 1]);
        }
        base = base[half - 1] < x ? base + half : base;
        len -= half;
    }
    return (size_t)(base - a) + (*base < x);
}

#define Q 1000000

int main(void) {
    pf_open();
    size_t nmax = (size_t)1 << 24;
    int *a = malloc(nmax * sizeof *a), *q = malloc(Q * sizeof *q);
    for (size_t i = 0; i < nmax; i++) a[i] = (int)(2 * i);
    typedef size_t (*fn)(const int *, size_t, int);
    struct { const char *name; fn f; } v[] = {{"branchy", lb_branchy}, {"tern", lb_tern}, {"cmov", lb_cmov}, {"prefetch", lb_prefetch}};

    printf("log2n,version,ns_per_query,miss_per_query,iters\n");
    for (int lg = 10; lg <= 24; lg += 2) {
        size_t n = (size_t)1 << lg;
        for (int i = 0; i < Q; i++) q[i] = (int)(rnd() % (2 * n));
        for (int i = 0; i < 1000; i++) {           /* все три согласны */
            size_t r = lb_branchy(a, n, q[i]);
            if (lb_cmov(a, n, q[i]) != r || lb_tern(a, n, q[i]) != r || lb_prefetch(a, n, q[i]) != r) { fprintf(stderr, "FAIL n=%zu\n", n); return 1; }
        }
        for (int k = 0; k < 4; k++) {
            double ns, miss;
            BENCH(Q, { size_t s = 0; for (int i = 0; i < Q; i++) s += v[k].f(a, n, q[i]); sink = (long)s; }, ns, miss);
            printf("%d,%s,%.3f,%.3f,%d\n", lg, v[k].name, ns, miss, lg);
        }
    }
    return 0;
}
