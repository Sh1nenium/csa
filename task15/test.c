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
#include <math.h>

float sum_f32_scalar(const float *, size_t), sum_f32_avx2(const float *, size_t);
float sum_f32_x1(const float *, size_t), sum_f32_x2(const float *, size_t), sum_f32_x4(const float *, size_t);
uint32_t sum_u32_scalar(const uint32_t *, size_t), sum_u32_avx2(const uint32_t *, size_t);
int32_t argmin_i32_scalar(const int32_t *, size_t), argmin_i32_avx2(const int32_t *, size_t);

static int check(size_t n, unsigned range) {
    float *f = guard(n * 4);
    uint32_t *u = guard(n * 4);
    int32_t *a = guard(n * 4);
    double sum = 0, mag = 0;
    for (size_t i = 0; i < n; i++) {
        u[i] = (uint32_t)rand() * 7u;
        a[i] = (int32_t)((unsigned)rand() % range) - (int32_t)(range / 2);
        f[i] = (float)(rand() % 2001 - 1000) / 1000;
        sum += f[i], mag += fabs(f[i]);
    }
    double eps = 1e-6 * mag + 1e-6;
    CHECK(fabs(sum_f32_avx2(f, n) - sum) <= eps);
    CHECK(fabs(sum_f32_x1(f, n) - sum) <= eps);
    CHECK(fabs(sum_f32_x2(f, n) - sum) <= eps);
    CHECK(fabs(sum_f32_x4(f, n) - sum) <= eps);
    CHECK(sum_u32_scalar(u, n) == sum_u32_avx2(u, n));
    CHECK(argmin_i32_scalar(a, n) == argmin_i32_avx2(a, n));
    if (n) {
        a[n - 1] = INT32_MIN;
        CHECK(argmin_i32_scalar(a, n) == argmin_i32_avx2(a, n));
        a[n / 2] = INT32_MIN;
        CHECK((size_t)argmin_i32_avx2(a, n) == n / 2);
        memset(a, 0x7f, n * 4);
        CHECK(argmin_i32_avx2(a, n) == 0);
    }
    munmap((void *)((uintptr_t)f & ~4095ul), n * 4);
    munmap((void *)((uintptr_t)u & ~4095ul), n * 4);
    munmap((void *)((uintptr_t)a & ~4095ul), n * 4);
    return 0;
}

int main(void) {
    for (size_t n = 0; n < 3100; n++)
        if (check(n, 5) || check(n, 1u << 30)) return 1;
    if (check(10000000, 5) || check(10000000, 1u << 30)) return 1;
    puts("ok");
}
