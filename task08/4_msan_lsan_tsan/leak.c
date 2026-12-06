#include <stdlib.h>
void *keep;
int main(void) {
    void *p = malloc(10);           /* без free */
    keep = NULL;
    (void)p;
    p = NULL;
    return 0;
}
