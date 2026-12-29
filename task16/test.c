#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>

static void *guard(size_t bytes) {
    size_t len = (bytes + 4095) / 4096 * 4096;
    char *p = mmap(0, len + 4096, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (p == MAP_FAILED || mprotect(p + len, 4096, PROT_NONE)) exit(2);
    return p + len - bytes;
}

#define CHECK(c) do { if (!(c)) { printf("FAIL n=%zu %s\n", n, #c); return 1; } } while (0)
#include "masks.h"

static int check(size_t n, int range) {
    int32_t *a = guard(n * 4), *want = guard(n * 4), *out = guard(n * 4);
    for (size_t i = 0; i < n; i++) a[i] = rand() % range - range / 2;
    const int32_t xs[] = {INT32_MIN, -range, -range / 4, 0, 1, range, INT32_MAX};
    compress_fn *f[] = {compress_lt_branchless, compress_lt_bits, compress_lt_avx2, compress_lt_avx512};
    for (int t = 0; t < 7; t++) {
        size_t c = count_lt_scalar(a, n, xs[t]);
        CHECK(c == count_lt_avx2(a, n, xs[t]));
        CHECK(c == count_lt_avx512(a, n, xs[t]));
        CHECK(c == compress_lt_scalar(a, n, xs[t], want));
        for (int j = 0; j < 4; j++) {
            CHECK(c == f[j](a, n, xs[t], out));
            CHECK(!c || !memcmp(want, out, c * 4));
        }
    }
    CHECK(argmin_scalar(a, n) == argmin_avx2(a, n));
    if (n) {
        a[n - 1] = a[n / 2] = INT32_MIN;
        CHECK((size_t)argmin_avx2(a, n) == n / 2);
        for (size_t i = 0; i < n; i++) a[i] = INT32_MAX;
        CHECK(argmin_avx2(a, n) == 0);
    }
    munmap((void *)((uintptr_t)a & ~4095ul), n * 4);
    munmap((void *)((uintptr_t)want & ~4095ul), n * 4);
    munmap((void *)((uintptr_t)out & ~4095ul), n * 4);
    return 0;
}

int main(void) {
    for (size_t n = 0; n < 1100; n++)
        if (check(n, 5) || check(n, 1 << 21)) return 1;
    if (check(1 << 20, 1 << 21)) return 1;
    puts("ok");
}
