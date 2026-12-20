/* таймер + счётчики perf_event_open: L1-промахи, L2-промахи, LLC-промахи, branch-misses */
#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <linux/perf_event.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <time.h>
#include <unistd.h>

enum { L1M, L2M, LLCM, BRM, NCNT };
static int cnt_fd[NCNT];

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}
static int cnt_one(uint32_t type, uint64_t config) {
    struct perf_event_attr a;
    memset(&a, 0, sizeof a);
    a.type = type; a.size = sizeof a; a.config = config;
    a.exclude_kernel = 1; a.exclude_hv = 1;
    int fd = (int)syscall(SYS_perf_event_open, &a, 0, -1, -1, 0);
    if (fd < 0) { perror("perf_event_open"); exit(1); }
    return fd;
}
static void cnt_open(void) {
    cnt_fd[L1M]  = cnt_one(PERF_TYPE_HW_CACHE, PERF_COUNT_HW_CACHE_L1D |
                   (PERF_COUNT_HW_CACHE_OP_READ << 8) | (PERF_COUNT_HW_CACHE_RESULT_MISS << 16));
    cnt_fd[L2M]  = cnt_one(PERF_TYPE_RAW, 0x3f24);      /* L2_RQSTS.MISS, Tiger Lake */
    cnt_fd[LLCM] = cnt_one(PERF_TYPE_HARDWARE, PERF_COUNT_HW_CACHE_MISSES);
    cnt_fd[BRM]  = cnt_one(PERF_TYPE_HARDWARE, PERF_COUNT_HW_BRANCH_MISSES);
}
static void cnt_read(double *v) {
    for (int i = 0; i < NCNT; i++) {
        uint64_t x = 0;
        if (read(cnt_fd[i], &x, sizeof x) != sizeof x) x = 0;
        v[i] = (double)x;
    }
}

/* прогон для прогрева + REPS замеров: T - минимум времени (с), C[] - счётчики того же прогона */
#ifndef REPS
#define REPS 5
#endif
#define BENCH(T, C, ...) do {                                          \
    double c0_[NCNT], c1_[NCNT]; T = 1e30;                             \
    __VA_ARGS__;                                                       \
    for (int r_ = 0; r_ < REPS; r_++) {                                \
        cnt_read(c0_); double t0_ = now();                             \
        __VA_ARGS__;                                                   \
        double t_ = now() - t0_; cnt_read(c1_);                        \
        if (t_ < T) { T = t_; for (int q_ = 0; q_ < NCNT; q_++) C[q_] = c1_[q_] - c0_[q_]; } \
    }                                                                  \
} while (0)
