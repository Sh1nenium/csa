#include "adt.h"
#include <stdlib.h>

int ring_init(ring *q, size_t capacity) {
    q->data = NULL;
    q->capacity = q->head = q->size = 0;
    if (capacity == 0 || (capacity & (capacity - 1))) return -1;   /* не степень двойки */
    q->data = malloc(capacity * sizeof *q->data);
    if (!q->data) return -1;
    q->capacity = capacity;
    return 0;
}

int ring_push(ring *q, int x) {
    if (q->size == q->capacity) return -1;
    q->data[(q->head + q->size) & (q->capacity - 1)] = x;          /* & вместо % */
    q->size++;
    return 0;
}

int ring_pop(ring *q, int *x) {
    if (q->size == 0) return -1;
    *x = q->data[q->head];
    q->head = (q->head + 1) & (q->capacity - 1);
    q->size--;
    return 0;
}

void ring_free(ring *q) {
    free(q->data);
    q->data = NULL;
    q->capacity = q->head = q->size = 0;
}
