#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <time.h>
#include <x86intrin.h>

__attribute__((noinline)) long add_asm(long a, long b) {
    __asm__("add %1, %0" : "+r"(a) : "r"(b));     /* x86: 2 операнда, a += b */
    return a;
}
__attribute__((noinline)) long add_c(long a, long b) { return a + b; }

static inline uint64_t rdtsc_v(void) {             /* volatile: не выкидывать, не сливать */
    uint32_t lo, hi;
    __asm__ volatile("rdtsc" : "=a"(lo), "=d"(hi));
    return ((uint64_t)hi << 32) | lo;
}
static inline uint64_t rdtsc_nv(void) {            /* без volatile */
    uint32_t lo, hi;
    __asm__("rdtsc" : "=a"(lo), "=d"(hi));
    return ((uint64_t)hi << 32) | lo;
}
static inline uint64_t rdtsc_mem(void) {           /* volatile + memory clobber */
    uint32_t lo, hi;
    __asm__ volatile("rdtsc" : "=a"(lo), "=d"(hi) : : "memory");
    return ((uint64_t)hi << 32) | lo;
}
__attribute__((noinline)) uint64_t two_nv(void) { return rdtsc_nv() - rdtsc_nv(); }
__attribute__((noinline)) uint64_t two_v(void)  { return rdtsc_v() - rdtsc_v(); }

static int g;
__attribute__((noinline)) uint64_t mem_v(void)   { g = 1; uint64_t t = rdtsc_v();   g = 2; return t; }
__attribute__((noinline)) uint64_t mem_clb(void) { g = 1; uint64_t t = rdtsc_mem(); g = 2; return t; }

static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec * 1e-9; }

volatile long vsink;
long chain[1 << 16];

int main(void) {
    long pairs[][2] = {{2, 3}, {-5, 3}, {-7, -8}, {100, -200}};
    for (int i = 0; i < 4; i++)
        printf("add_asm(%ld, %ld) = %ld, a+b = %ld\n", pairs[i][0], pairs[i][1],
               add_asm(pairs[i][0], pairs[i][1]), add_c(pairs[i][0], pairs[i][1]));

    /* TSC против clock_gettime: частота TSC */
    double t0 = now(); uint64_t c0 = rdtsc_v(), c1 = __rdtsc();
    while (now() - t0 < 0.2) {}
    double t1 = now(); uint64_t c2 = rdtsc_v();
    printf("TSC: %.3f ГГц (rdtsc/clock_gettime за 0.2 с); __rdtsc - asm = %lld тиков\n",
           (c2 - c0) / (t1 - t0) / 1e9, (long long)(c1 - c0));

    /* пустой цикл и цепочка зависимых загрузок, тиков TSC на итерацию */
    long n = 10000000;
    uint64_t a = rdtsc_v();
    for (long i = 0; i < n; i++) __asm__ volatile("");
    uint64_t b = rdtsc_v();
    for (long i = 0; i < (1 << 16); i++) chain[i] = (i * 40503 + 1) & 0xffff;   /* перестановка не нужна: цепочка */
    long j = 0;
    uint64_t c = rdtsc_v();
    for (long i = 0; i < n; i++) j = chain[j];
    uint64_t d = rdtsc_v();
    vsink = j;
    unsigned aux;
    uint64_t best[3] = {~0ull, ~0ull, ~0ull};      /* минимум из 100: первый замер ловит прерывания */
    for (int k = 0; k < 100; k++) {
        uint64_t x0 = rdtsc_v(), x1 = rdtsc_v();
        uint64_t y0 = __rdtscp(&aux), y1 = __rdtscp(&aux);
        _mm_lfence(); uint64_t z0 = rdtsc_v(); _mm_lfence(); uint64_t z1 = rdtsc_v();
        if (x1 - x0 < best[0]) best[0] = x1 - x0;
        if (y1 - y0 < best[1]) best[1] = y1 - y0;
        if (z1 - z0 < best[2]) best[2] = z1 - z0;
    }
    printf("пустой цикл: %.2f тика/итер, зависимые загрузки: %.2f тика/итер\n",
           (double)(b - a) / n, (double)(d - c) / n);
    printf("подряд (min из 100): rdtsc %llu, rdtscp %llu, lfence+rdtsc %llu тиков\n",
           (unsigned long long)best[0], (unsigned long long)best[1], (unsigned long long)best[2]);
    vsink = (long)two_nv() + (long)two_v() + (long)mem_v() + (long)mem_clb();
    return 0;
}
