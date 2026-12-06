#include <stdio.h>
__attribute__((noinline)) int foo(int *x, short *y) {
    *x = 5;
    *y = 10;                        /* short* на int - strict aliasing */
    return *x;
}
int main(void) { int i = 0; printf("foo = %d\n", foo(&i, (short *)&i)); return 0; }
