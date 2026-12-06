#include <stdio.h>
__attribute__((noinline)) float read_aligned(float *p) {
    float *q = __builtin_assume_aligned(p, 32);    /* обещаем выравнивание 32 */
    return q[0] + q[1];
}
int main(void) {
    static float buf[16] __attribute__((aligned(32))) = {1, 2, 3, 4};
    printf("%f\n", read_aligned((float *)((char *)buf + 1)));   /* заведомо невыровнен */
    return 0;
}
