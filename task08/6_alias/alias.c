#include <stdio.h>
void add(int *a, const int *b, const int *c, int n) {
    for (int i = 0; i < n; i++) a[i] = b[i] + c[i];
}
void add_r(int *restrict a, const int *restrict b, const int *restrict c, int n) {
    for (int i = 0; i < n; i++) a[i] = b[i] + c[i];
}
/* пересекающиеся буферы: dst = a + 1, src = a */
void twice(int *dst, const int *src, int n) {
    for (int i = 0; i < n; i++) dst[i] = src[i] * 2;
}
void twice_r(int *restrict dst, const int *restrict src, int n) {
    for (int i = 0; i < n; i++) dst[i] = src[i] * 2;
}
int main(void) {
    int a[16], b[16];
    for (int i = 0; i < 16; i++) a[i] = b[i] = 1;
    twice(a + 1, a, 15);
    twice_r(b + 1, b, 15);          /* UB: restrict обещает непересечение */
    printf("twice  : "); for (int i = 0; i < 16; i++) printf("%d ", a[i]); puts("");
    printf("twice_r: "); for (int i = 0; i < 16; i++) printf("%d ", b[i]); puts("");
    return 0;
}
