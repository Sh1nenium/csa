#include <stdlib.h>
int main(void) {
    int *p = malloc(10 * sizeof *p);
    free(p);
    return p[0];                    /* heap-use-after-free, чтение */
}
