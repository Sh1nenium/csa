/* 3. AoS и SoA, 10^7 точек; печатает нс/точку и ГБ/с прочитанных данных */
#include "common.h"
typedef struct { float x, y, z; } PointAoS;
typedef struct { float *x, *y, *z; } PointsSoA;

__attribute__((noinline)) float sum_x_aos(const PointAoS *p, size_t n) {
    float s = 0; for (size_t i = 0; i < n; i++) s += p[i].x; return s;
}
__attribute__((noinline)) float sum_x_soa(const PointsSoA *p, size_t n) {
    const float *x = p->x;
    float s = 0; for (size_t i = 0; i < n; i++) s += x[i]; return s;
}
__attribute__((noinline)) float sum_xyz_aos(const PointAoS *p, size_t n) {
    float a = 0, b = 0, c = 0;
    for (size_t i = 0; i < n; i++) { a += p[i].x; b += p[i].y; c += p[i].z; }
    return a + b + c;
}
__attribute__((noinline)) float sum_xyz_soa(const PointsSoA *p, size_t n) {
    const float *x = p->x, *y = p->y, *z = p->z;
    float a = 0, b = 0, c = 0;
    for (size_t i = 0; i < n; i++) { a += x[i]; b += y[i]; c += z[i]; }
    return a + b + c;
}

int main(void) {
    size_t n = 10000000;
    PointAoS *a = malloc(n * sizeof *a);
    PointsSoA s = {malloc(n * 4), malloc(n * 4), malloc(n * 4)};
    for (size_t i = 0; i < n; i++) {
        a[i].x = s.x[i] = (float)(i & 1); a[i].y = s.y[i] = 1; a[i].z = s.z[i] = 2;
    }
    volatile float sink; double t, c[NCNT] = {0};
    cnt_open();
#define ROW(NAME, B, CALL) do { BENCH(t, c, sink = CALL);                        \
        printf("%-12s %.3f нс/точку  %2d Б/точку  %5.1f ГБ/с  LLC %.3f\n", NAME, \
               t * 1e9 / n, B, B * n / t / 1e9, c[LLCM] / n); } while (0)
    ROW("x AoS", 12, sum_x_aos(a, n));
    ROW("x SoA", 4, sum_x_soa(&s, n));
    ROW("x,y,z AoS", 12, sum_xyz_aos(a, n));
    ROW("x,y,z SoA", 12, sum_xyz_soa(&s, n));
    (void)sink;
    return 0;
}
