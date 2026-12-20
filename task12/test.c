/* проверки на граничных случаях; CHECK не выключается через NDEBUG */
#include "adt.h"
#include <stdio.h>
#include <stdlib.h>

static int checks;
#define CHECK(c) do { checks++; if (!(c)) { printf("ПРОВАЛ %s:%d: %s\n", __FILE__, __LINE__, #c); exit(1); } } while (0)

static void test_vec(void) {
    vec v; int x = -1;
    vec_init(&v);
    CHECK(vec_pop(&v, &x) == -1 && vec_get(&v, 0, &x) == -1);            /* пустой */
    CHECK(vec_push(&v, 7) == 0 && v.size == 1);                          /* один */
    CHECK(vec_get(&v, 0, &x) == 0 && x == 7 && vec_get(&v, 1, &x) == -1);
    CHECK(vec_pop(&v, &x) == 0 && x == 7 && v.size == 0);
    for (int i = 0; i < 100000; i++) CHECK(vec_push(&v, i) == 0);
    CHECK(v.size == 100000 && v.capacity == 131072);                     /* рост вдвое */
    for (size_t i = 0; i < v.size; i++) CHECK(vec_get(&v, i, &x) == 0 && x == (int)i);
    CHECK(vec_get(&v, (size_t)-1, &x) == -1);
    vec_free(&v);
    CHECK(v.data == NULL && v.size == 0);
    vec_free(&v);                                                        /* повторно - безопасно */
}

static void test_list(void) {
    list l = {0}; int x;
    list_reverse(&l);
    CHECK(list_pop_front(&l, &x) == -1 && l.head == NULL);
    CHECK(list_push_front(&l, 5) == 0);
    list_reverse(&l);
    CHECK(list_pop_front(&l, &x) == 0 && x == 5 && l.size == 0);
    for (int i = 0; i < 1000; i++) CHECK(list_push_front(&l, i) == 0);
    list_reverse(&l);                                                    /* теперь 0, 1, 2, ... */
    for (int i = 0; i < 500; i++) CHECK(list_pop_front(&l, &x) == 0 && x == i);
    CHECK(l.size == 500);
    list_free(&l);
    CHECK(l.head == NULL && l.size == 0);
}

static void test_ring(void) {
    ring q; int x;
    CHECK(ring_init(&q, 0) == -1 && ring_init(&q, 6) == -1);
    CHECK(ring_init(&q, 8) == 0 && ring_pop(&q, &x) == -1);
    for (int i = 0; i < 8; i++) CHECK(ring_push(&q, i) == 0);
    CHECK(ring_push(&q, 8) == -1 && q.size == 8);                        /* полна */
    for (int i = 0; i < 8; i++) CHECK(ring_pop(&q, &x) == 0 && x == i);
    int in = 0, out = 0;                                                 /* 10^6 операций вперемешку */
    unsigned r = 12345;
    for (int op = 0; op < 1000000; op++) {
        r = r * 1103515245u + 12345u;
        if ((r >> 16) & 1) { int full = q.size == 8; CHECK(ring_push(&q, in) == (full ? -1 : 0)); in += !full; }
        else { int empty = q.size == 0; CHECK(ring_pop(&q, &x) == (empty ? -1 : 0)); if (!empty) { CHECK(x == out); out++; } }
        CHECK(q.size == (size_t)(in - out) && q.capacity == 8);
    }
    ring_free(&q);
}

static void test_hmap(void) {
    hmap *m = hmap_new(); int x;
    CHECK(m && hmap_get(m, 1, &x) == -1 && hmap_remove(m, 1) == -1);
    CHECK(hmap_put(m, 0, 10) == 0 && hmap_put(m, UINT64_MAX, 20) == 0);  /* крайние ключи */
    CHECK(hmap_put(m, 0, 11) == 0 && hmap_size(m) == 2);                 /* повтор = замена */
    CHECK(hmap_get(m, 0, &x) == 0 && x == 11);
    CHECK(hmap_get(m, UINT64_MAX, &x) == 0 && x == 20);
    CHECK(hmap_remove(m, 0) == 0 && hmap_remove(m, 0) == -1 && hmap_remove(m, UINT64_MAX) == 0);
    for (int i = 0; i < 100000; i++) CHECK(hmap_put(m, (uint64_t)i * 1024, i) == 0);
    size_t nb, col, len;
    hmap_stats(m, &nb, &col, &len);
    CHECK(hmap_size(m) == 100000 && 100000 * 10 <= nb * 7);              /* заполнение <= 0.7 */
    for (int i = 0; i < 100000; i += 2) CHECK(hmap_remove(m, (uint64_t)i * 1024) == 0);
    for (int i = 0; i < 100000; i++)
        CHECK(hmap_get(m, (uint64_t)i * 1024, &x) == (i % 2 ? 0 : -1) && (i % 2 == 0 || x == i));
    CHECK(hmap_size(m) == 50000);
    hmap_free(m);
    hmap_free(NULL);

    m = hmap_new_fixed(1);                                               /* всё в одной цепочке */
    for (int i = 0; i < 10; i++) CHECK(hmap_put(m, i, i) == 0);
    CHECK(hmap_remove(m, 0) == 0 && hmap_remove(m, 5) == 0 && hmap_remove(m, 9) == 0);  /* начало, середина, конец */
    for (int i = 0; i < 10; i++) CHECK(hmap_get(m, i, &x) == (i == 0 || i == 5 || i == 9 ? -1 : 0));
    hmap_free(m);
}

int main(void) {
    test_vec(); test_list(); test_ring(); test_hmap();
    printf("ок, проверок: %d\n", checks);
    return 0;
}
