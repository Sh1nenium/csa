/* BFS: CSR против списков смежности на указателях; n = 10^6, m = 10^7 (ориентированные рёбра) */
#include "common.h"
typedef struct edge { uint32_t to; struct edge *next; } edge;
static uint64_t st = 88172645463325252ull;
static uint64_t rng(void) { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st; }
static uint32_t *q;

static size_t bfs_csr(const size_t *off, const uint32_t *e, size_t n, uint32_t src, int *dist) {
    for (size_t i = 0; i < n; i++) dist[i] = -1;
    size_t h = 0, t = 0;
    dist[src] = 0; q[t++] = src;
    while (h < t) {
        uint32_t v = q[h++];
        for (size_t k = off[v]; k < off[v + 1]; k++)
            if (dist[e[k]] < 0) { dist[e[k]] = dist[v] + 1; q[t++] = e[k]; }
    }
    return t;
}
static size_t bfs_list(edge *const *adj, size_t n, uint32_t src, int *dist) {
    for (size_t i = 0; i < n; i++) dist[i] = -1;
    size_t h = 0, t = 0;
    dist[src] = 0; q[t++] = src;
    while (h < t) {
        uint32_t v = q[h++];
        for (edge *e = adj[v]; e; e = e->next)
            if (dist[e->to] < 0) { dist[e->to] = dist[v] + 1; q[t++] = e->to; }
    }
    return t;
}

int main(void) {
    size_t n = 1000000, m = 10000000;
    uint32_t *from = malloc(m * 4), *to = malloc(m * 4), *e = malloc(m * 4);
    size_t *off = calloc(n + 1, sizeof *off), *pos = malloc(n * sizeof *pos);
    int *d1 = malloc(n * 4), *d2 = malloc(n * 4);
    q = malloc(n * 4);
    for (size_t i = 0; i < m; i++) { from[i] = rng() % n; to[i] = rng() % n; off[from[i] + 1]++; }
    for (size_t i = 0; i < n; i++) { off[i + 1] += off[i]; pos[i] = off[i]; }
    for (size_t i = 0; i < m; i++) e[pos[from[i]]++] = to[i];

    edge **rnd = calloc(n, sizeof *rnd), **seq = calloc(n, sizeof *seq);
    for (size_t i = 0; i < m; i++) {                       /* узлы в порядке прихода рёбер - вразброс */
        edge *x = malloc(sizeof *x); *x = (edge){to[i], rnd[from[i]]}; rnd[from[i]] = x;
    }
    for (size_t v = 0; v < n; v++)                         /* те же списки, узлы вершины подряд */
        for (size_t k = off[v]; k < off[v + 1]; k++) { edge *x = malloc(sizeof *x); *x = (edge){e[k], seq[v]}; seq[v] = x; }

    double t, c[NCNT] = {0}; size_t r;
    cnt_open();
    BENCH(t, c, r = bfs_csr(off, e, n, 0, d1));
    int far = 0; for (size_t i = 0; i < n; i++) if (d1[i] > far) far = d1[i];
    printf("достигнуто %zu, макс. расстояние %d\n", r, far);
#define ROW(NAME, MB) printf("%s: %.0f мс, LLC %.1f млн, L1 %.1f млн, branch %.1f млн, рёбра %.0f МБ\n", NAME, t * 1e3, c[LLCM] / 1e6, c[L1M] / 1e6, c[BRM] / 1e6, (double)(MB))
    ROW("CSR", (m * 4 + n * 8) / 1e6);
    BENCH(t, c, r = bfs_list(rnd, n, 0, d2));
    if (memcmp(d1, d2, n * 4)) { puts("ОШИБКА"); return 1; }
    ROW("списки, узлы вразброс", (m * 32 + n * 8) / 1e6);       /* malloc(16) занимает 32 Б */
    BENCH(t, c, r = bfs_list(seq, n, 0, d2));
    if (memcmp(d1, d2, n * 4)) { puts("ОШИБКА"); return 1; }
    ROW("списки, узлы подряд", (m * 32 + n * 8) / 1e6);
    return 0;
}
