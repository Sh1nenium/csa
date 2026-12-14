/* частота ядра: цепочка зависимых add, 1 такт каждый */
#include <time.h>
static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}
static double ghz(void) {
    long x = 0, it = 50000000;
    double t0 = now();
    for (long k = 0; k < it; k++)
        __asm__ volatile("add $1,%0\n\tadd $1,%0\n\tadd $1,%0\n\tadd $1,%0\n\t"
                         "add $1,%0\n\tadd $1,%0\n\tadd $1,%0\n\tadd $1,%0" : "+r"(x));
    return 8.0 * it / (now() - t0) / 1e9;
}
