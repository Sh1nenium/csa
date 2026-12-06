/* F. PGO: та же сумма с if, что в A, на 10^6 случайных 0..99.  ./f_pgo P */
#include "common.h"

__attribute__((noinline)) long sum_if(const int *a, size_t n, int p) {
    long s = 0;
    for (size_t i = 0; i < n; i++)
        if (a[i] < p) s += a[i];
    return s;
}

int main(int argc, char **argv) {
    pf_open();
    int p = argc > 1 ? atoi(argv[1]) : 50;
    size_t N = 1000000;
    int *a = malloc(N * sizeof *a);
    for (size_t i = 0; i < N; i++) a[i] = (int)(rnd() % 100);
    double ns, miss;
    BENCH(N, sink = sum_if(a, N, p), ns, miss);
    printf("%d,%.4f,%.4f\n", p, ns, miss);
    return 0;
}
