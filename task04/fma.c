/* 4. a*b + c: с FMA и без */
#include <stdio.h>

__attribute__((noinline)) float madd(float a, float b, float c) {
    return a * b + c;
}

int main(void) {
    /* volatile - чтобы компилятор не посчитал всё заранее */
    volatile float a = 1.0f + 0x1p-23f, b = 1.0f - 0x1p-23f, c = -1.0f;
    float r = madd(a, b, c);
    printf("a*b+c = %.9g (%a)\n", r, r);
    return 0;
}
