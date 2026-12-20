/* хеш-таблица с цепочками, число корзин - степень двойки */
#include "adt.h"
#include <stdlib.h>

typedef struct entry { uint64_t key; int value; struct entry *next; } entry;
struct hmap { entry **b; size_t nb, size; int fixed; };

static size_t hash(uint64_t x) {               /* перемешивание из MurmurHash3 */
    x ^= x >> 33; x *= 0xff51afd7ed558ccdull;
    x ^= x >> 33; x *= 0xc4ceb9fe1a85ec53ull;
    x ^= x >> 33;
    return (size_t)x;
}

static hmap *make(size_t nb, int fixed) {
    hmap *m = malloc(sizeof *m);
    if (!m) return NULL;
    m->b = calloc(nb, sizeof *m->b);
    if (!m->b) { free(m); return NULL; }
    m->nb = nb; m->size = 0; m->fixed = fixed;
    return m;
}
hmap *hmap_new(void) { return make(16, 0); }
hmap *hmap_new_fixed(size_t nb) { return nb && !(nb & (nb - 1)) ? make(nb, 1) : NULL; }

void hmap_free(hmap *m) {
    if (!m) return;
    for (size_t i = 0; i < m->nb; i++)
        for (entry *e = m->b[i], *next; e; e = next) { next = e->next; free(e); }
    free(m->b);
    free(m);
}

/* ссылка на указатель, который указывает на ключ (или на NULL в конце цепочки) */
static entry **find(const hmap *m, uint64_t key) {
    entry **p = &m->b[hash(key) & (m->nb - 1)];
    while (*p && (*p)->key != key) p = &(*p)->next;
    return p;
}

static int rehash(hmap *m, size_t nb) {        /* узлы переносим, не выделяя заново */
    entry **b = calloc(nb, sizeof *b);
    if (!b) return -1;
    for (size_t i = 0; i < m->nb; i++)
        for (entry *e = m->b[i], *next; e; e = next) {
            size_t j = hash(e->key) & (nb - 1);
            next = e->next;
            e->next = b[j];
            b[j] = e;
        }
    free(m->b);
    m->b = b; m->nb = nb;
    return 0;
}

int hmap_put(hmap *m, uint64_t key, int value) {
    entry **p = find(m, key);
    if (*p) { (*p)->value = value; return 0; }
    if (!m->fixed && (m->size + 1) * 10 > m->nb * 7) {              /* больше 0.7 */
        if (rehash(m, m->nb * 2)) return -1;
        p = find(m, key);
    }
    entry *e = malloc(sizeof *e);
    if (!e) return -1;
    *e = (entry){key, value, NULL};
    *p = e;
    m->size++;
    return 0;
}

int hmap_get(const hmap *m, uint64_t key, int *value) {
    entry *e = *find(m, key);
    if (!e) return -1;
    *value = e->value;
    return 0;
}

int hmap_remove(hmap *m, uint64_t key) {
    entry **p = find(m, key), *e = *p;
    if (!e) return -1;
    *p = e->next;
    free(e);
    m->size--;
    return 0;
}

size_t hmap_size(const hmap *m) { return m->size; }

void hmap_stats(const hmap *m, size_t *nbuckets, size_t *collisions, size_t *longest) {
    size_t used = 0, mx = 0;
    for (size_t i = 0; i < m->nb; i++) {
        size_t len = 0;
        for (entry *e = m->b[i]; e; e = e->next) len++;
        used += len > 0;
        if (len > mx) mx = len;
    }
    *nbuckets = m->nb; *collisions = m->size - used; *longest = mx;
}
