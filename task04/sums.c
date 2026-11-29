/* 2. сумма 1/i, i = 1..n, в float четырьмя способами */
#include <math.h>
#include <stdio.h>

#define N 10000000

static float forward(void) {
    float s = 0;
    for (int i = 1; i <= N; i++) s += 1.0f / i;
    return s;
}

static float backward(void) {
    float s = 0;
    for (int i = N; i >= 1; i--) s += 1.0f / i;
    return s;
}

static float pairwise(int lo, int hi) {         /* [lo, hi] */
    if (hi - lo < 8) {
        float s = 0;
        for (int i = lo; i <= hi; i++) s += 1.0f / i;
        return s;
    }
    int mid = lo + (hi - lo) / 2;
    return pairwise(lo, mid) + pairwise(mid + 1, hi);
}

static float kahan(void) {
    float s = 0, c = 0;                         /* c - потерянные младшие биты */
    for (int i = 1; i <= N; i++) {
        float y = 1.0f / i - c;
        float t = s + y;
        c = (t - s) - y;
        s = t;
    }
    return s;
}

int main(void) {
    long double exact = 0;
    for (int i = N; i >= 1; i--) exact += 1.0L / i;

    struct { const char *name; float v; } r[] = {
        {"forward", forward()}, {"backward", backward()},
        {"pairwise", pairwise(1, N)}, {"kahan", kahan()},
    };
    printf("| способ | результат | отн. ошибка |\n|---|---|---|\n");
    printf("| exact (long double) | %.10Lf | - |\n", exact);
    for (int k = 0; k < 4; k++)
        printf("| %s | %.10f | %.2e |\n", r[k].name, r[k].v,
               (double)fabsl((r[k].v - exact) / exact));
    return 0;
}
