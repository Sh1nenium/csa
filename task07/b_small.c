/* B. маленькие функции: if (jcc) / тернарный / маска; + короткое замыкание */
#include "common.h"

int absdiff_if(int x, int y);   /* branchy.c */
int relu_if(int x);
int max_if(int x, int y);
void add_pos_if(int *p, int a);
void add_pos_goto(int *p, int a);

__attribute__((noinline)) int absdiff_tern(int x, int y) { return x > y ? x - y : y - x; }
__attribute__((noinline)) int relu_tern(int x)           { return x >= 0 ? x : 0; }
__attribute__((noinline)) int max_tern(int x, int y)     { return x > y ? x : y; }

__attribute__((noinline)) int absdiff_mask(int x, int y) {
    int d = x - y, m = d >> 31;            /* m = 0 или -1 (все единицы) */
    return (d ^ m) - m;
}
__attribute__((noinline)) int relu_mask(int x)       { return x & ~(x >> 31); }
__attribute__((noinline)) int max_mask(int x, int y) { int d = x - y; return x - (d & (d >> 31)); }

/* if, но обычный -O2: сделает ли компилятор cmov сам? (только для asm) */
__attribute__((noinline)) int absdiff_if_o2(int x, int y) { if (x > y) return x - y; return y - x; }
__attribute__((noinline)) int relu_if_o2(int x)           { if (x >= 0) return x; return 0; }
__attribute__((noinline)) int max_if_o2(int x, int y)     { if (x > y) return x; return y; }

/* короткое замыкание без ветки по a; проверку p убрать нельзя */
static int dummy;
__attribute__((noinline)) void add_pos_safe(int *p, int a) {
    int *q = p ? p : &dummy;               /* cmov по указателю */
    *q += a & -(a > 0);                    /* пишет ВСЕГДА, иногда 0 */
}

#define M 100000
static int xs[M], ys[M];

static void fill(int kind, int rel) {      /* rel: 0 - x>y, 1 - x>=0 (relu), 2 - x<y */
    for (int i = 0; i < M; i++) {
        int a = (int)(rnd() % 1000), b = (int)(rnd() % 1000);
        if (kind == 0) { xs[i] = a - 500; ys[i] = b - 500; }                /* случайно */
        else if (kind == 1) {                                               /* всегда одно */
            if (rel == 1) { xs[i] = a; ys[i] = 0; }
            else { xs[i] = rel == 0 ? a + 1000 : a; ys[i] = rel == 0 ? b : b + 1000; }
        } else {                                                            /* чередование */
            int up = i & 1;
            if (rel == 1) { xs[i] = up ? a : -a - 1; ys[i] = 0; }
            else { xs[i] = up ? a + 1000 : a; ys[i] = up ? b : b + 1000; }
        }
    }
}

#define RUN2(F) do { long s = 0; for (int i = 0; i < M; i++) s += F(xs[i], ys[i]); sink = s; } while (0)
#define RUN1(F) do { long s = 0; for (int i = 0; i < M; i++) s += F(xs[i]); sink = s; } while (0)

int main(void) {
    pf_open();
    const char *kinds[] = {"random", "same", "alternate"};
    printf("func,data,version,ns_per_call,miss_per_call\n");
    double ns, miss;
    for (int k = 0; k < 3; k++) {
#define ROW(FN, V, BODY) BENCH(M, BODY, ns, miss); \
        printf("%s,%s,%s,%.4f,%.4f\n", FN, kinds[k], V, ns, miss)
        fill(k, 2);
        ROW("absdiff", "if", RUN2(absdiff_if)); ROW("absdiff", "tern", RUN2(absdiff_tern)); ROW("absdiff", "mask", RUN2(absdiff_mask));
        fill(k, 1);
        ROW("relu", "if", RUN1(relu_if));       ROW("relu", "tern", RUN1(relu_tern));       ROW("relu", "mask", RUN1(relu_mask));
        fill(k, 0);
        ROW("max", "if", RUN2(max_if));         ROW("max", "tern", RUN2(max_tern));         ROW("max", "mask", RUN2(max_mask));
    }
    /* короткое замыкание: проверка корректности на всех комбинациях */
    int ok = 1;
    for (int a = -2; a <= 2; a++) {
        int x1 = 7, x2 = 7, x3 = 7;
        add_pos_if(&x1, a); add_pos_goto(&x2, a); add_pos_safe(&x3, a);
        add_pos_if(NULL, a); add_pos_goto(NULL, a); add_pos_safe(NULL, a);
        ok &= x1 == x2 && x2 == x3;
    }
    fprintf(stderr, "add_pos: %s\n", ok ? "OK" : "FAIL");
    sink = absdiff_if_o2(1, 2) + relu_if_o2(1) + max_if_o2(1, 2);
    return 0;
}
