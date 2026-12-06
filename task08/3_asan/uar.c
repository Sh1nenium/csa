#include <stdio.h>
__attribute__((noinline)) int *bad(void) {
    int local = 42;
    int *volatile p = &local;       /* volatile - чтобы компилятор не вернул NULL */
    return p;
}
int main(void) {
    int *p = bad();
    printf("%d\n", *p);             /* stack-use-after-return */
    return 0;
}
