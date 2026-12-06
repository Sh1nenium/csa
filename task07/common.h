/* общее: таймер, счётчик branch-misses (perf_event_open), медиана, ГСЧ */
#define _GNU_SOURCE
#include <linux/perf_event.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <time.h>
#include <unistd.h>

#define REPS 7

static volatile long sink;

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

static int pf_fd = -1;
static void pf_open(void) {
    struct perf_event_attr a;
    memset(&a, 0, sizeof a);
    a.type = PERF_TYPE_HARDWARE;
    a.size = sizeof a;
    a.config = PERF_COUNT_HW_BRANCH_MISSES;
    a.exclude_kernel = 1;
    a.exclude_hv = 1;
    pf_fd = (int)syscall(SYS_perf_event_open, &a, 0, -1, -1, 0);
}
static uint64_t pf_read(void) {
    uint64_t v = 0;
    if (pf_fd < 0 || read(pf_fd, &v, sizeof v) != sizeof v) return 0;
    return v;
}

static int cmp_d(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}
static double median(double *v, int n) {
    qsort(v, n, sizeof *v, cmp_d);
    return v[n / 2];
}

static uint64_t rng = 12345;               /* фиксированный seed */
static uint32_t rnd(void) {                /* xorshift64 */
    rng ^= rng << 13; rng ^= rng >> 7; rng ^= rng << 17;
    return (uint32_t)(rng >> 32);
}

/* прогрев + REPS замеров; ns и промахов на элемент (медианы) */
#define BENCH(ITEMS, BODY, NS, MISS) do {                              \
    double t_[REPS], m_[REPS];                                         \
    BODY;                                                              \
    for (int r_ = 0; r_ < REPS; r_++) {                                \
        uint64_t m0_ = pf_read(); double t0_ = now();                  \
        BODY;                                                          \
        t_[r_] = now() - t0_; m_[r_] = (double)(pf_read() - m0_);      \
    }                                                                  \
    NS = median(t_, REPS) * 1e9 / (ITEMS);                             \
    MISS = median(m_, REPS) / (ITEMS);                                 \
} while (0)
