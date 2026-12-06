/* C. таблица вместо сравнений, разделение данных, булевы флаги */
#include "common.h"

#define N 1000000

/* 1. 'a'..'z': сравнения против таблицы 256 байт */
static unsigned char lower_tab[256];
__attribute__((noinline)) long cnt_cmp(const unsigned char *s, size_t n) {
    long c = 0;
    for (size_t i = 0; i < n; i++) c += s[i] >= 'a' && s[i] <= 'z';
    return c;
}
__attribute__((noinline)) long cnt_tab(const unsigned char *s, size_t n) {
    long c = 0;
    for (size_t i = 0; i < n; i++) c += lower_tab[s[i]];
    return c;
}

/* 2. заказы buy/sell: ветка в одном цикле против разбиения на два массива */
struct order { int qty, price, buy; };
__attribute__((noinline)) long orders_branch(const struct order *o, size_t n) {
    long buy = 0, sell = 0;
    for (size_t i = 0; i < n; i++) {
        if (o[i].buy) buy += (long)o[i].qty * o[i].price;
        else          sell += o[i].qty;            /* разная работа в ветках */
    }
    return buy - sell;
}
static struct order bufb[N], bufs[N];
__attribute__((noinline)) long orders_split(const struct order *o, size_t n) {
    size_t nb = 0, ns = 0;
    for (size_t i = 0; i < n; i++) {               /* разбиение: запись в оба, сдвиг одного */
        bufb[nb] = o[i]; bufs[ns] = o[i];
        nb += o[i].buy; ns += !o[i].buy;
    }
    long buy = 0, sell = 0;
    for (size_t i = 0; i < nb; i++) buy += (long)bufb[i].qty * bufb[i].price;
    for (size_t i = 0; i < ns; i++) sell += bufs[i].qty;
    return buy - sell;
}

/* 3. булевы флаги: условный инкремент и условное обнуление */
__attribute__((noinline)) long inc_if(const int *a, size_t n, int t) {
    long c = 0;
    for (size_t i = 0; i < n; i++) if (a[i] > t) c++;
    return c;
}
__attribute__((noinline)) long inc_arith(const int *a, size_t n, int t) {
    long c = 0;
    for (size_t i = 0; i < n; i++) c += a[i] > t;
    return c;
}
__attribute__((noinline)) long zero_if(const int *a, size_t n, int t) {
    long s = 0;
    for (size_t i = 0; i < n; i++) { long v = a[i]; if (v > t) v = 0; s += v; }
    return s;
}
__attribute__((noinline)) long zero_arith(const int *a, size_t n, int t) {
    long s = 0;
    for (size_t i = 0; i < n; i++) s += a[i] * (long)(a[i] <= t);
    return s;
}

static unsigned char txt[N], bytes[N];
static struct order ord[N];
static int vals[N];

int main(void) {
    pf_open();
    for (int c = 'a'; c <= 'z'; c++) lower_tab[c] = 1;
    const char *sample = "the quick brown fox jumps over the lazy dog, THE END. 42 ";
    size_t sl = strlen(sample);
    for (size_t i = 0; i < N; i++) {
        bytes[i] = (unsigned char)rnd();              /* случайные 0..255 */
        txt[i] = (unsigned char)sample[rnd() % sl];   /* текст */
        ord[i] = (struct order){(int)(rnd() % 100), (int)(rnd() % 1000), (int)(rnd() & 1)};
        vals[i] = (int)(rnd() % 100);
    }
    double ns, miss;
    printf("test,data,version,ns_per_el,miss_per_el,result\n");
#define ROW(T, D, V, EXPR) do { long res_ = 0; BENCH(N, res_ = EXPR; sink = res_, ns, miss); \
        printf("%s,%s,%s,%.4f,%.4f,%ld\n", T, D, V, ns, miss, res_); } while (0)
    ROW("lower", "random_bytes", "cmp", cnt_cmp(bytes, N));
    ROW("lower", "random_bytes", "table", cnt_tab(bytes, N));
    ROW("lower", "text", "cmp", cnt_cmp(txt, N));
    ROW("lower", "text", "table", cnt_tab(txt, N));
    ROW("orders", "random", "branch", orders_branch(ord, N));
    ROW("orders", "random", "split", orders_split(ord, N));
    ROW("inc", "random", "if", inc_if(vals, N, 49));
    ROW("inc", "random", "arith", inc_arith(vals, N, 49));
    ROW("zero", "random", "if", zero_if(vals, N, 49));
    ROW("zero", "random", "arith", zero_arith(vals, N, 49));
    return 0;
}
