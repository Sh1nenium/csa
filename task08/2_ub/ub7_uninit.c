#include <stdio.h>
__attribute__((noinline)) int read_uninit(int flag) {
    int x;                          /* не инициализирована */
    if (flag) x = 1;
    return x;                       /* flag = 0 - чтение мусора */
}
int main(int argc, char **argv) { (void)argv; printf("x = %d\n", read_uninit(argc > 5)); return 0; }
