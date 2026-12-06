"""Цепочка версий heat: каждая = предыдущая + одно изменение. python3 make_versions.py"""
s = open('src/v1_fix.c', encoding='utf-8').read()


def sub(s, a, b, cnt=1):
    assert s.count(a) == cnt, (a[:60], s.count(a))
    return s.replace(a, b)


def save(name, text):
    open(f'src/{name}.c', 'w', encoding='utf-8').write(text)
    return text


# v2: step построчно (i снаружи, j внутри) - подряд по памяти
s = save('v2_rows', sub(s, """    for (int j = 1; j < n - 1; j++) {
        for (int i = 1; i < n - 1; i++) {
            size_t k = (size_t)i * (size_t)n + (size_t)j;

            float am""", """    for (int i = 1; i < n - 1; i++) {
        for (int j = 1; j < n - 1; j++) {
            size_t k = (size_t)i * (size_t)n + (size_t)j;

            float am"""))

# v3: alpha из таблицы вместо ?: - нет условного перехода на случайных данных
s = sub(s, "__attribute__((noinline))\nstatic void step(",
        "static const float ALPHA[2] = {ALPHA_POLYMER, ALPHA_METAL};\n\n"
        "__attribute__((noinline))\nstatic void step(")
for v, idx in [('am', 'k'), ('an', 'k - 1'), ('as', 'k + 1'),
               ('aw', 'k - (size_t)n'), ('ae', 'k + (size_t)n')]:
    s = sub(s, f"float {v} = metal[{idx}] ? ALPHA_METAL : ALPHA_POLYMER;",
            f"float {v} = ALPHA[metal[{idx}]];")
s = save('v3_lut', s)

# v4: статистика тоже построчно (три функции)
s = save('v4_stats', sub(s, """    for (int j = 1; j < n - 1; j++) {
        for (int i = 1; i < n - 1; i++)""", """    for (int i = 1; i < n - 1; i++) {
        for (int j = 1; j < n - 1; j++)""", 3))

# v5: обмен указателей вместо копирования next -> cur
s = save('v5_swap', sub(s, """        step(cur, next, metal, n);

        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++)
                cur[(size_t)i * (size_t)n + (size_t)j] =
                    next[(size_t)i * (size_t)n + (size_t)j];
        }
""", """        step(cur, next, metal, n);

        float *tmp = cur;       /* границы обеих сеток = 0, их никто не пишет */
        cur = next;
        next = tmp;
"""))

# v6: материал uint8_t вместо int - 1 байт на ячейку вместо 4
for a, b in [("static void init_materials(int *metal,", "static void init_materials(uint8_t *metal,"),
             ("metal[k] = (int)(rng_next", "metal[k] = (uint8_t)(rng_next"),
             ("const int *metal, int n)", "const uint8_t *metal, int n)"),
             ("    int *metal = malloc(", "    uint8_t *metal = malloc(")]:
    s = sub(s, a, b)
s = save('v6_u8', s)

# гипотеза: FTZ/DAZ поверх v6
h = sub(s, "#include <string.h>\n", "#include <string.h>\n#include <xmmintrin.h>\n")
h = sub(h, "    init_materials(metal, cells);\n",
        "    _mm_setcsr(_mm_getcsr() | 0x8040);     /* FTZ + DAZ */\n    init_materials(metal, cells);\n")
save('h_ftz', h)
