/* Четыре бинарных поиска (+ Eytzinger с prefetch).
   ./search → "n версия нс LLC/запрос branch/запрос L1/запрос" */
#include "common.h"
#include <algorithm>
#include <vector>
#include <random>

static const int *lb_std(const int *a, int n, int x) {
    const int *p = std::lower_bound(a, a + n, x);
    return p == a + n ? nullptr : p;
}

static const int *lb_branchless(const int *a, int n, int x) {
    const int *end = a + n;
    while (n > 1) {
        int half = n / 2;
        a += (size_t)(a[half - 1] < x) * half;
        n -= half;
    }
    a += *a < x;
    return a == end ? nullptr : a;
}

/* t[1..n]; ответ - последний узел, где шли влево: отбрасываем хвост единиц и один ноль */
static const int *lb_eytzinger(const int *t, int n, int x) {
    unsigned k = 1;
    while (k <= (unsigned)n) k = 2 * k + (t[k] < x);
    k >>= __builtin_ffs(~k);
    return k ? t + k : nullptr;
}
static const int *lb_eytz_pf(const int *t, int n, int x) {
    size_t k = 1;
    while (k <= (size_t)n) {
        __builtin_prefetch(t + k * 16);            /* 16 внуков через 4 уровня - одна линия */
        k = 2 * k + (t[k] < x);
    }
    k >>= __builtin_ffsll(~(long long)k);
    return k ? t + k : nullptr;
}

/* узел 16 ключей = 1 линия, у узла k дети k*17+1 .. k*17+17 */
static const int *lb_btree(const int *t, int n, int x) {
    size_t blocks = ((size_t)n + 15) / 16, k = 0;
    const int *res = nullptr;
    while (k < blocks) {
        const int *b = t + k * 16;
        int r = 0;
        for (int i = 0; i < 16; i++) r += b[i] < x; /* gcc делает из этого SIMD */
        if (r < 16) res = b + r;
        k = k * 17 + 1 + r;
    }
    return res;
}

static size_t build_eytz(const int *a, int n, int *t, size_t i, size_t k) {
    if (k <= (size_t)n) {
        i = build_eytz(a, n, t, i, 2 * k);
        t[k] = a[i++];
        i = build_eytz(a, n, t, i, 2 * k + 1);
    }
    return i;
}
static size_t build_btree(const int *a, int n, int *t, size_t i, size_t k) {
    if (k < ((size_t)n + 15) / 16) {
        for (int j = 0; j < 16; j++) {
            i = build_btree(a, n, t, i, k * 17 + 1 + j);
            t[k * 16 + j] = i < (size_t)n ? a[i] : INT32_MAX;
            i++;
        }
        i = build_btree(a, n, t, i, k * 17 + 17);
    }
    return i;
}

int main() {
    const int Q = 1000000;
    std::mt19937 g(12345);
    std::vector<int> q(Q), want(Q);
    cnt_open();
    for (int e = 10; e <= 26; e++) {
        int n = 1 << e;
        size_t bytes = (size_t)n * 4 + 64;
        int *a = (int *)aligned_alloc(64, bytes), *t = (int *)aligned_alloc(64, bytes);
        long long range = 0;
        for (int i = 0; i < n; i++) { range += 1 + g() % 31; a[i] = (int)range; }    /* разные, по возрастанию */
        for (int i = 0; i < Q; i++) {
            q[i] = (int)(g() % (unsigned)(range + 2));
            const int *p = lb_std(a, n, q[i]);
            want[i] = p ? *p : -1;
        }
        volatile long sink = 0;
        auto run = [&](const char *name, const int *d, auto f) {
            for (int i = 0; i < Q; i++) {
                const int *p = f(d, n, q[i]);
                if ((p ? *p : -1) != want[i]) { printf("ОШИБКА %s n=%d x=%d\n", name, n, q[i]); exit(1); }
            }
            double tm, c[NCNT] = {0};
            BENCH(tm, c, { long s = 0; for (int i = 0; i < Q; i++) s += (long)f(d, n, q[i]); sink = s; });
            printf("%d %s %.2f %.3f %.3f %.3f\n", n, name, tm * 1e9 / Q, c[LLCM] / Q, c[BRM] / Q, c[L1M] / Q);
            fflush(stdout);
        };
        run("std", a, [](const int *d, int n, int x) { return lb_std(d, n, x); });
        run("branchless", a, [](const int *d, int n, int x) { return lb_branchless(d, n, x); });
        build_eytz(a, n, t, 0, 1);
        run("eytzinger", t, [](const int *d, int n, int x) { return lb_eytzinger(d, n, x); });
        run("eytz+prefetch", t, [](const int *d, int n, int x) { return lb_eytz_pf(d, n, x); });
        build_btree(a, n, t, 0, 0);
        run("btree16", t, [](const int *d, int n, int x) { return lb_btree(d, n, x); });
        (void)sink;
        free(a); free(t);
    }
}
