#include <stdio.h>
int main(int argc, char **argv) {
    (void)argv;
    int a[2];
    if (a[argc != 1])               /* ветвление по неинициализированному */
        puts("yes");
    return 0;
}
