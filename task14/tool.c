/* gen FILE N | sum FILE | check FILE | text BIN TXT | inmem IN OUT (весь файл в RAM, qsort) */
#define _GNU_SOURCE
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#define B 131072
static uint64_t buf[B];

static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec * 1e-9; }
static FILE *xf(const char *n, const char *m) { FILE *f = fopen(n, m); if (!f) { perror(n); exit(1); } return f; }
static int cmp(const void *a, const void *b) { uint64_t x = *(const uint64_t *)a, y = *(const uint64_t *)b; return (x > y) - (x < y); }

int main(int argc, char **argv) {
    if (argc < 3) return 2;
    if (!strcmp(argv[1], "gen")) {
        uint64_t s = 88172645463325252ull; size_t n = strtoull(argv[3], 0, 10);
        FILE *f = xf(argv[2], "wb");
        while (n) {
            size_t c = n < B ? n : B;
            for (size_t i = 0; i < c; i++) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; buf[i] = s; }
            if (fwrite(buf, 8, c, f) != c) { perror("write"); return 1; }
            n -= c;
        }
        fflush(f); fsync(fileno(f)); fclose(f);
    } else if (!strcmp(argv[1], "sum") || !strcmp(argv[1], "check")) {
        /* сумма и сумма квадратов не зависят от порядка: те же числа или нет */
        FILE *f = xf(argv[2], "rb"); size_t c, n = 0; uint64_t s = 0, q = 0, prev = 0, bad = 0;
        while ((c = fread(buf, 8, B, f)) > 0)
            for (size_t i = 0; i < c; i++, n++) { bad += buf[i] < prev; prev = buf[i]; s += prev; q += prev * prev; }
        fclose(f);
        if (argv[1][0] == 'c' && bad) { printf("НЕ ОТСОРТИРОВАН: %lu\n", bad); return 1; }
        printf("%zu %016lx %016lx\n", n, s, q);
    } else if (!strcmp(argv[1], "text")) {
        FILE *f = xf(argv[2], "rb"), *o = xf(argv[3], "w"); size_t c;
        while ((c = fread(buf, 8, B, f)) > 0) for (size_t i = 0; i < c; i++) fprintf(o, "%016lx\n", buf[i]);
        fclose(f); fclose(o);
    } else if (!strcmp(argv[1], "inmem")) {
        FILE *f = xf(argv[2], "rb"), *o; posix_fadvise(fileno(f), 0, 0, POSIX_FADV_DONTNEED);
        fseek(f, 0, SEEK_END); size_t n = (size_t)ftell(f) / 8; rewind(f);
        uint64_t *a = malloc(n * 8); double t0 = now();
        if (!a || fread(a, 8, n, f) != n) return 1;
        double t1 = now(); qsort(a, n, 8, cmp); double t2 = now();
        o = xf(argv[3], "wb"); if (fwrite(a, 8, n, o) != n) return 1;
        fflush(o); fsync(fileno(o)); fclose(o);
        printf("чтение %.1f, qsort %.1f, запись %.1f, всего %.1f с, %.3f ГБ/с\n", t1 - t0, t2 - t1, now() - t2, now() - t0, n * 8 / (now() - t0) / 1e9);
    } else return 2;
    return 0;
}
