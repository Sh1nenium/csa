/* Внешняя сортировка uint64: куски по M чисел -> k-путевое слияние с буферами по B чисел.
   ./extsort in out M k B */
#define _GNU_SOURCE
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <time.h>
#include <unistd.h>

typedef uint64_t u64;
static size_t rd_bytes, wr_bytes;

static void die(const char *s) { perror(s); exit(1); }
static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}
static double cpu(void) {
    struct rusage r; getrusage(RUSAGE_SELF, &r);
    return r.ru_utime.tv_sec + r.ru_utime.tv_usec * 1e-6;
}
/* читает до n чисел, возвращает сколько прочитал */
static size_t get(int fd, u64 *p, size_t n) {
    size_t done = 0;
    while (done < n * 8) {
        ssize_t r = read(fd, (char *)p + done, n * 8 - done);
        if (r < 0) die("read");
        if (r == 0) break;
        done += (size_t)r;
    }
    rd_bytes += done;
    return done / 8;
}
static void put(int fd, const u64 *p, size_t n) {
    size_t done = 0;
    while (done < n * 8) {
        ssize_t r = write(fd, (const char *)p + done, n * 8 - done);
        if (r < 0) die("write");
        done += (size_t)r;
    }
    wr_bytes += done;
}
static int xopen(const char *name, int flags) {
    int fd = open(name, flags, 0644);
    if (fd < 0) die(name);
    return fd;
}
static void run_name(char *s, const char *out, int id) { snprintf(s, 512, "%s.run%d", out, id); }

/* 8 проходов по байту; результат снова в a */
static void radix(u64 *a, u64 *tmp, size_t n) {
    for (int sh = 0; sh < 64; sh += 8) {
        size_t pos[256] = {0}, s = 0;
        for (size_t i = 0; i < n; i++) pos[(a[i] >> sh) & 255]++;
        for (int b = 0; b < 256; b++) { size_t c = pos[b]; pos[b] = s; s += c; }
        for (size_t i = 0; i < n; i++) tmp[pos[(a[i] >> sh) & 255]++] = a[i];
        u64 *x = a; a = tmp; tmp = x;
    }
}

typedef struct { int fd; u64 *buf; size_t i, n; } src;

static int refill(src *s, size_t B) { s->n = get(s->fd, s->buf, B); s->i = 0; return s->n > 0; }

/* куча из источников, наверху наименьшая голова */
static void sift(src *h, int n, int i) {
    src x = h[i]; u64 v = x.buf[x.i];
    for (int c; (c = 2 * i + 1) < n; i = c) {
        if (c + 1 < n && h[c + 1].buf[h[c + 1].i] < h[c].buf[h[c].i]) c++;
        if (v <= h[c].buf[h[c].i]) break;
        h[i] = h[c];
    }
    h[i] = x;
}

/* сливает куски first..first+k-1 в dst и удаляет их */
static void merge(const char *out, const char *dst, int first, int k, size_t B) {
    char name[512];
    src *h = malloc((size_t)k * sizeof *h);
    u64 *mem = malloc((size_t)(k + 1) * B * 8), *ob = mem + (size_t)k * B;
    if (!h || !mem) die("malloc");
    int n = 0; size_t o = 0;
    for (int j = 0; j < k; j++) {
        run_name(name, out, first + j);
        src s = {xopen(name, O_RDONLY), mem + (size_t)j * B, 0, 0};
        unlink(name);                               /* файл исчезнет, когда закроем */
        if (refill(&s, B)) h[n++] = s; else close(s.fd);
    }
    for (int i = n / 2 - 1; i >= 0; i--) sift(h, n, i);
    int fd = xopen(dst, O_WRONLY | O_CREAT | O_TRUNC);
    while (n > 0) {
        ob[o++] = h[0].buf[h[0].i++];
        if (o == B) { put(fd, ob, o); o = 0; }
        if (h[0].i == h[0].n && !refill(&h[0], B)) { close(h[0].fd); h[0] = h[--n]; }
        if (n > 0) sift(h, n, 0);
    }
    put(fd, ob, o);
    close(fd);
    free(mem); free(h);
}

int main(int argc, char **argv) {
    if (argc != 6) { fprintf(stderr, "extsort in out M k B\n"); return 2; }
    const char *out = argv[2];
    size_t M = strtoull(argv[3], 0, 10), B = strtoull(argv[5], 0, 10);
    int k = atoi(argv[4]);
    if (M == 0 || B == 0 || k < 2) return 2;
    char name[512], dst[512];

    int in = xopen(argv[1], O_RDONLY);
    posix_fadvise(in, 0, 0, POSIX_FADV_DONTNEED);   /* выкинуть вход из page cache */
    double t0 = now();
    u64 *a = malloc(M * 8), *tmp = malloc(M * 8);
    if (!a || !tmp) die("malloc");
    int runs = 0; size_t n, total = 0;
    while ((n = get(in, a, M)) > 0) {
        radix(a, tmp, n);
        run_name(name, out, runs++);
        int fd = xopen(name, O_WRONLY | O_CREAT | O_TRUNC);
        put(fd, a, n);
        close(fd);
        total += n;
    }
    close(in); free(a); free(tmp);
    double t1 = now();

    int first = 0, cnt = runs, next = runs, passes = 0;
    while (cnt > 1) {                                /* один проход: cnt кусков -> ceil(cnt / k) */
        int made = 0;
        for (int i = 0; i < cnt; i += k) {
            run_name(dst, out, next + made++);
            merge(out, dst, first + i, cnt - i < k ? cnt - i : k, B);
        }
        first = next; next += made; cnt = made; passes++;
    }
    if (runs) {
        run_name(name, out, first);
        if (rename(name, out)) die("rename");
    } else close(xopen(out, O_WRONLY | O_CREAT | O_TRUNC));
    int fd = xopen(out, O_RDONLY);
    fsync(fd); close(fd);
    double t2 = now();
    printf("%d %zu %d %d %.1f %.1f %.1f %.1f %.2f %.2f %.3f\n", k, B * 8, runs, passes, t1 - t0, t2 - t1,
           t2 - t0, cpu(), rd_bytes / 1e9, wr_bytes / 1e9, total * 8 / (t2 - t0) / 1e9);
    return 0;
}
