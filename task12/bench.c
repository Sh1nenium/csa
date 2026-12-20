#define _POSIX_C_SOURCE 200809L
#include "adt.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}
static uint64_t st = 88172645463325252ull;
static uint64_t rng(void) { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st; }
static volatile long sink;
/* лучший из R */
#define BEST(T, R, ...) do { T = 1e30; for (int r_ = 0; r_ < (R); r_++) { double t0_ = now(); __VA_ARGS__; double t_ = now() - t0_; if (t_ < T) T = t_; } } while (0)

static long sum_vec(const vec *v) { long s = 0; for (size_t i = 0; i < v->size; i++) s += v->data[i]; return s; }
static long sum_list(const list *l) { long s = 0; for (node *p = l->head; p; p = p->next) s += p->value; return s; }

int main(void) {
    enum { N = 1000000 };
    double t;

    puts("## сумма 10^6, нс/эл");
    vec v; vec_init(&v); list l = {0};
    for (int i = 0; i < N; i++) { vec_push(&v, i); list_push_front(&l, i); }
    BEST(t, 7, sink = sum_vec(&v));   printf("vec %.3f\n", t * 1e9 / N);
    BEST(t, 7, sink = sum_list(&l));  printf("list, узлы подряд %.3f\n", t * 1e9 / N);
    node **p = malloc(N * sizeof *p);                         /* те же узлы в случайном порядке */
    size_t k = 0;
    for (node *q = l.head; q; q = q->next) p[k++] = q;
    for (size_t i = N - 1; i > 0; i--) { size_t j = rng() % (i + 1); node *q = p[i]; p[i] = p[j]; p[j] = q; }
    for (size_t i = 0; i < N; i++) p[i]->next = i + 1 < N ? p[i + 1] : NULL;
    l.head = p[0];
    BEST(t, 7, sink = sum_list(&l));  printf("list, узлы вразброс %.3f\n", t * 1e9 / N);
    free(p); list_free(&l); vec_free(&v);

    puts("## вставка в начало: n, vec мс, list мс");
    for (int n = 10; n <= 100000; n *= 10) {
        double tv, tl;
        int rep = n <= 1000 ? 1000 : 1;
        int *a = malloc((size_t)n * sizeof *a);
        BEST(tv, 3, for (int r = 0; r < rep; r++) { for (int i = 0; i < n; i++) { memmove(a + 1, a, (size_t)i * sizeof *a); a[0] = i; } sink = a[0]; });
        BEST(tl, 3, for (int r = 0; r < rep; r++) { for (int i = 0; i < n; i++) list_push_front(&l, i); list_free(&l); });
        printf("%d %.6f %.6f\n", n, tv * 1e3 / rep, tl * 1e3 / rep);
        free(a);
    }

    puts("## рост массива, 10^6 push: мс, раз блок переехал");
    for (int dbl = 1; dbl >= 0; dbl--) {
        int *a = NULL; size_t cap = 0; long moved = 0;
        double t0 = now();
        for (size_t i = 0; i < N; i++) {
            if (i == cap) {
                cap = dbl ? (cap ? cap * 2 : 4) : cap + 1;
                uintptr_t old = (uintptr_t)a;
                a = realloc(a, cap * sizeof *a);
                if (!a) return 1;
                moved += (uintptr_t)a != old;
            }
            a[i] = (int)i;
        }
        printf("%s %.2f %ld\n", dbl ? "x2" : "+1", (now() - t0) * 1e3, moved);
        sink = a[N - 1]; free(a);
    }

    puts("## ring: push+pop, нс на пару");
    ring q; ring_init(&q, 1024); int x = 0;
    BEST(t, 5, for (int i = 0; i < N; i++) { ring_push(&q, i); ring_pop(&q, &x); });
    sink = x;
    printf("%.2f\n", t * 1e9 / N);
    ring_free(&q);

    puts("## hmap, 100000 ключей: корзин, заполнение, вставка нс, поиск нс, промах нс, коллизий, макс. цепочка");
    enum { K = 100000 };
    uint64_t *key = malloc(K * sizeof *key), *miss = malloc(K * sizeof *miss);
    for (int i = 0; i < K; i++) { key[i] = rng(); miss[i] = rng(); }
    static const size_t nbs[] = {0, 1024, 16384, 65536, 131072, 262144, 1048576};
    for (unsigned b = 0; b < sizeof nbs / sizeof *nbs; b++) {
        double ti = 1e30, tg, tm; hmap *m = NULL; size_t nb, col, len;
        for (int r = 0; r < 5; r++) {
            hmap_free(m);
            m = nbs[b] ? hmap_new_fixed(nbs[b]) : hmap_new();
            double t0 = now();
            for (int i = 0; i < K; i++) hmap_put(m, key[i], i);
            t = now() - t0; if (t < ti) ti = t;
        }
        BEST(tg, 5, long s = 0; for (int i = 0; i < K; i++) { hmap_get(m, key[i], &x); s += x; } sink = s);
        BEST(tm, 5, long s = 0; for (int i = 0; i < K; i++) s += hmap_get(m, miss[i], &x); sink = s);
        hmap_stats(m, &nb, &col, &len);
        printf("%s%zu %.2f %.1f %.1f %.1f %zu %zu\n", nbs[b] ? "" : "растёт:", nb, (double)K / nb,
               ti * 1e9 / K, tg * 1e9 / K, tm * 1e9 / K, col, len);
        hmap_free(m);
    }
    free(key); free(miss);
    return 0;
}
