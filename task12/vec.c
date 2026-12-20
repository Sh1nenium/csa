#include "adt.h"
#include <stdlib.h>

void vec_init(vec *v) { v->data = NULL; v->size = v->capacity = 0; }

void vec_free(vec *v) { free(v->data); vec_init(v); }

int vec_push(vec *v, int x) {
    if (v->size == v->capacity) {
        size_t cap = v->capacity ? v->capacity * 2 : 4;
        int *p = realloc(v->data, cap * sizeof *p);   /* не в v->data: при NULL старый блок жив */
        if (!p) return -1;
        v->data = p;
        v->capacity = cap;
    }
    v->data[v->size++] = x;
    return 0;
}

int vec_pop(vec *v, int *x) {
    if (v->size == 0) return -1;
    *x = v->data[--v->size];
    return 0;
}

int vec_get(const vec *v, size_t i, int *x) {
    if (i >= v->size) return -1;
    *x = v->data[i];
    return 0;
}
