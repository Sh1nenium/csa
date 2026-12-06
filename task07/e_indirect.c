/* E. switch на 8 значений / массив указателей на функции / прямой вызов */
#include "common.h"

__attribute__((noinline)) int op0(int x) { return x + 1; }
__attribute__((noinline)) int op1(int x) { return x - 3; }
__attribute__((noinline)) int op2(int x) { return x * 3; }
__attribute__((noinline)) int op3(int x) { return x ^ 0x55; }
__attribute__((noinline)) int op4(int x) { return x >> 1; }
__attribute__((noinline)) int op5(int x) { return x + 7; }
__attribute__((noinline)) int op6(int x) { return x * 5; }
__attribute__((noinline)) int op7(int x) { return ~x; }
static int (*const table[8])(int) = {op0, op1, op2, op3, op4, op5, op6, op7};

__attribute__((noinline)) int via_switch(int k, int x) {
    switch (k) {
    case 0: return x + 1;    case 1: return x - 3;
    case 2: return x * 3;    case 3: return x ^ 0x55;
    case 4: return x >> 1;   case 5: return x + 7;
    case 6: return x * 5;    case 7: return ~x;
    }
    return 0;
}
__attribute__((noinline)) int via_ptr(int k, int x) { return table[k](x); }
__attribute__((noinline)) int via_direct(int k, int x) { (void)k; return op3(x); }
static inline int op3_inline(int x) { return x ^ 0x55; }
__attribute__((noinline)) int via_inline(int k, int x) { (void)k; return op3_inline(x); }

/* редкая ошибка: cold - код уезжает в .text.unlikely */
__attribute__((cold, noinline)) void bad_key(int k) {
    fprintf(stderr, "bad key %d\n", k);
    exit(1);
}

#define M 1000000
static unsigned char keys[M];

int main(void) {
    pf_open();
    const char *seq[] = {"const", "cycle", "random"};
    typedef int (*fn)(int, int);
    struct { const char *name; fn f; } v[] = {
        {"switch", via_switch}, {"fptr", via_ptr}, {"direct", via_direct}, {"inline", via_inline}};
    printf("seq,version,ns_per_call,miss_per_call\n");
    for (int s = 0; s < 3; s++) {
        for (int i = 0; i < M; i++) keys[i] = (unsigned char)(s == 0 ? 3 : s == 1 ? i % 8 : (int)(rnd() % 8));
        for (int i = 0; i < M; i++) if (keys[i] > 7) bad_key(keys[i]);
        for (int k = 0; k < 4; k++) {
            double ns, miss;
            BENCH(M, { int x = 1; for (int i = 0; i < M; i++) x = v[k].f(keys[i], x); sink = x; }, ns, miss);
            printf("%s,%s,%.4f,%.4f\n", seq[s], v[k].name, ns, miss);
        }
    }
    return 0;
}
