#include <stdlib.h>
int lib_sum(int n) {                /* ошибка внутри библиотеки: n + 1 элементов */
    int *v = malloc(n * sizeof *v);
    int s = 0;
    for (int i = 0; i <= n; i++) v[i] = i;
    for (int i = 0; i < n; i++) s += v[i];
    free(v);
    return s;
}
