/* Открытая адресация против цепочек, 2^22 слотов/корзин, заполнение 50/70/90% */
#include "common.h"
#define CAP ((size_t)1 << 22)
#define MASK (CAP - 1)
#define EMPTY 0                                   /* ключ 0 занят под "пусто" */

struct entry { uint64_t key; uint32_t value; };
static struct entry *tab;
typedef struct node { uint64_t key; uint32_t value; struct node *next; } node;
static node **head;

static inline size_t hash(uint64_t x) {
    x ^= x >> 33; x *= 0xff51afd7ed558ccdull; x ^= x >> 33; return (size_t)x;
}
static uint64_t st = 88172645463325252ull;
static uint64_t rng(void) { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st; }  /* 0 не бывает */

static void put(uint64_t key, uint32_t value) {
    size_t i = hash(key) & MASK;
    while (tab[i].key != EMPTY && tab[i].key != key) i = (i + 1) & MASK;
    tab[i].key = key; tab[i].value = value;
}
static int get(uint64_t key, uint32_t *value) {
    size_t i = hash(key) & MASK;
    while (tab[i].key != EMPTY) {
        if (tab[i].key == key) { *value = tab[i].value; return 1; }
        i = (i + 1) & MASK;
    }
    return 0;
}
static void cput(uint64_t key, uint32_t value) {
    node **p = &head[hash(key) & MASK];
    for (node *e = *p; e; e = e->next) if (e->key == key) { e->value = value; return; }
    node *e = malloc(sizeof *e);
    if (!e) exit(1);
    *e = (node){key, value, *p};
    *p = e;
}
static int cget(uint64_t key, uint32_t *value) {
    for (node *e = head[hash(key) & MASK]; e; e = e->next) if (e->key == key) { *value = e->value; return 1; }
    return 0;
}
static void cfree(void) {
    for (size_t i = 0; i < CAP; i++) for (node *e = head[i], *x; e; e = x) { x = e->next; free(e); }
}

int main(void) {
    uint64_t *key = malloc(CAP * 8), *q = malloc(CAP * 8), *miss = malloc(CAP * 8);
    tab = aligned_alloc(64, CAP * sizeof *tab); head = malloc(CAP * sizeof *head);
    volatile long sink; double t, c[NCNT] = {0};
    cnt_open();
    printf("load table put_ns get_ns miss_ns get_LLC miss_LLC probes_hit probes_miss\n");
    for (int load = 50; load <= 90; load += 20) {
        size_t n = CAP / 100 * load;
        for (size_t i = 0; i < n; i++) { key[i] = q[i] = rng(); miss[i] = rng(); }
        for (size_t i = n - 1; i > 0; i--) { size_t j = rng() % (i + 1); uint64_t x = q[i]; q[i] = q[j]; q[j] = x; }  /* спрашиваем не в порядке вставки */
        for (int kind = 0; kind < 2; kind++) {
            double tp = 1e30, tg, tm, lg, lm, ph = 0, pm = 0;
            for (int r = 0; r < 3; r++) {
                if (kind) { if (r) cfree(); memset(head, 0, CAP * sizeof *head); }
                else memset(tab, 0, CAP * sizeof *tab);
                double t0 = now();
                if (kind) for (size_t i = 0; i < n; i++) cput(key[i], (uint32_t)i);
                else      for (size_t i = 0; i < n; i++) put(key[i], (uint32_t)i);
                t = now() - t0; if (t < tp) tp = t;
            }
#define GET(F, A) ({ long s = 0; uint32_t v = 0; for (size_t i = 0; i < n; i++) { s += F(A[i], &v); s += v & 1; } s; })
            for (size_t i = 0; i < n; i++) {                       /* проверка */
                uint32_t v;
                if (!(kind ? cget : get)(key[i], &v) || v != i || (kind ? cget : get)(miss[i], &v)) { puts("ОШИБКА"); return 1; }
            }
            if (kind) BENCH(t, c, sink = GET(cget, q)); else BENCH(t, c, sink = GET(get, q));
            tg = t; lg = c[LLCM];
            if (kind) BENCH(t, c, sink = GET(cget, miss)); else BENCH(t, c, sink = GET(get, miss));
            tm = t; lm = c[LLCM];
            for (size_t i = 0; i < n; i++) {                       /* сколько ячеек/узлов смотрим */
                if (kind) {
                    for (node *e = head[hash(q[i]) & MASK]; e; e = e->next) { ph++; if (e->key == q[i]) break; }
                    for (node *e = head[hash(miss[i]) & MASK]; e; e = e->next) pm++;
                } else {
                    size_t j = hash(q[i]) & MASK; ph++; while (tab[j].key != q[i]) { j = (j + 1) & MASK; ph++; }
                    j = hash(miss[i]) & MASK; pm++; while (tab[j].key != EMPTY) { j = (j + 1) & MASK; pm++; }
                }
            }
            printf("%d %s %.1f %.1f %.1f %.2f %.2f %.2f %.2f\n", load, kind ? "chain" : "open",
                   tp * 1e9 / n, tg * 1e9 / n, tm * 1e9 / n, lg / n, lm / n, ph / n, pm / n);
            fflush(stdout);
        }
        cfree();
    }
    (void)sink;
    return 0;
}
