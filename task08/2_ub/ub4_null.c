#include <stddef.h>
#include <stdio.h>
__attribute__((noinline)) int get(int *p) {
    int v = *p;                     /* сначала разыменовали */
    if (p == NULL) {                /* потом проверили - поздно */
        puts("p == NULL");
        return -1;
    }
    return v;
}
int main(void) { printf("get(NULL) = %d\n", get(NULL)); return 0; }
