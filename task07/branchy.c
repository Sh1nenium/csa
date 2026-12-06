/* ветвящиеся версии: собираются с -fno-if-conversion -fno-if-conversion2,
   чтобы в цикле остался настоящий jcc */
#include <stddef.h>

long sum_if(const int *a, size_t n, int p) {               /* A */
    long s = 0;
    for (size_t i = 0; i < n; i++)
        if (a[i] < p) s += a[i];
    return s;
}

int absdiff_if(int x, int y) { if (x > y) return x - y; return y - x; }   /* B */
int relu_if(int x)           { if (x >= 0) return x; return 0; }
int max_if(int x, int y)     { if (x > y) return x; return y; }

void add_pos_if(int *p, int a) {                            /* B: короткое замыкание */
    if (p && a > 0) *p += a;
}
void add_pos_goto(int *p, int a) {
    if (!p) goto out;
    if (a <= 0) goto out;
    *p += a;
out:
    return;
}

size_t lb_branchy(const int *a, size_t n, int x) {         /* D */
    size_t lo = 0, hi = n;
    while (lo < hi) {
        size_t mid = lo + (hi - lo) / 2;
        if (a[mid] < x) lo = mid + 1;
        else hi = mid;
    }
    return lo;
}
