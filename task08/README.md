# Задание 8 — флаги, UB, санитайзеры, restrict, inline asm

`./run.sh` (все части) или `./run.sh 2 5` (выбранные) → `logs/partN.txt`, `asm/`, `1_flags/flags.png`.
i5-11400H, gcc 15.2, clang 21.1, valgrind, WSL2, `taskset -c 2`. Без clang/valgrind run.sh эти куски пропускает (`sudo apt install -y clang valgrind`).

## 1. Флаги (`add_arrays`, 10⁶ int32, медиана 5 запусков × медиана 5)
| | O0 | O1 | O2 | O3 | O3 native |
|---|---|---|---|---|---|
| нс/эл | 1.87 | 0.95 | 0.69 | 0.47 | **0.42** |
| .text, Б | 2498 | 2406 | 2375 | 2687 | 2859 |
| SIMD в цикле | — | — | **—** | `paddd xmm` | `vpaddd ymm` |

## 2. UB (`-O0` / `-O2` / UBSan)
| | -O0 | -O2 | asm -O2 | UBSan |
|---|---|---|---|---|
| `x+1 > x`, INT_MAX | 1 | 1 | `mov eax,1` | **молчит** |
| `-1 << 8` | −256 | −256 | `sal` | ловит |
| `1UL << 64` | 0 | 0 | `xor eax,eax` | ловит |
| `if (!p) puts; *p` | segv | segv | **`mov eax,[rdi]`** — проверки нет | ловит |
| `i <= 10` в `int[10]` | 0 | **1** | `mov eax,1` | ловит |
| int* / short* на одно | 10 | **5** | `mov eax,5` | молчит |
| неинициализированная | 0 | **1** | `mov eax,1` | молчит |

## 3–5. Санитайзеры
| | -O0 | -O1 |
|---|---|---|
| heap overflow | ловит | **не ловит** |
| stack overflow | ловит | **не ловит** |
| global / UAF / use-after-return | ловит | ловит |
| MSan (clang), ветка по неинициализированному | ловит | **не ловит** |

Цена, сумма 10⁸ int `-O2`: plain **0.031 с**, ASan 0.088 (**×2.8**), UBSan 0.070 (×2.3), valgrind 0.283 (**×9**).
Ошибка в .so (`v[n]` за `malloc(n)`): без санитайзера — `Fatal glibc error: malloc.c … assertion failed`, ASan в .so — точная строка `lib.c:5`, ASan только в main — **тишина, ответ 45**, valgrind на обычном бинарнике — `Invalid write of size 4 … lib.c:5`, `0 bytes after a block of size 40`.

## 6. restrict, `1 1 1 …`, `twice(a+1, a)`
- без restrict: `1 2 4 8 … 32768` (как написано);
- restrict `-O2`: `1 2 2 2 2 4 2 …`, `-O3`: `1 2 2 2 … 4 2 2` — **мусор и разный**.

## 7. Контракты
- `half(-1)` = 0, `half_assume(-1)` = **−1**: `[[assume(x>=0)]]` убрал `shr 31; add` — остался голый `sar`.
- `sw(7)` с `__builtin_unreachable` = **80**: switch стал формулой `(k*5+5)*2`, без проверки. С проверкой — `cmp 4; cmovnb`, −1.
- `__builtin_assume_aligned(p+1, 32)`: 0.000000, UBSan gcc **не проверяет**.

## 8. inline asm
TSC 2.688 ГГц. Подряд (min из 100): `rdtsc` 16–18, `rdtscp` 22–28, `lfence;rdtsc` 22–26 тиков. Пустой цикл 0.33 тика/итер, зависимые загрузки ~12.

## Находки
- **-O2 не векторизует `x[i]=y[i]+z[i]`**: указатели могут пересекаться, нужна версия цикла с проверкой — дешёвая модель -O2 так не делает, -O3 делает. Вот и весь ×1.5 между O2 и O3. native — `ymm`, но не `zmm`.
- **UBSan не видит `x+1 > x`**: gcc свернул в 1 ещё до инструментации, даже на -O0. Проверять нечего.
- **ub4 — классика**: разыменование после проверки → gcc выкинул проверку целиком (раз `*p` есть, p не NULL).
- **ub5 «всегда находит»**: чтение `t[10]` — UB, значит цикл «обязан» выйти раньше → `return 1`.
- **ASan на -O1 пропустил heap и stack**: heap — `malloc`+запись+`free` удалены целиком (`main: mov eax,0`); stack — массив нулевой, gcc вернул 0 без загрузки. Нет обращения — нечего ловить. **Тестировать с санитайзером на -O0/-O1 с -g и следить, чтобы ошибку не выкинули.**
- **MSan на clang -O1 тоже промолчал**: `main` → `xor eax,eax; ret` — чтение неинициализированного = undef, ветку вместе с `puts("yes")` выкинули. На -O0 — `use-of-uninitialized-value uninit.c:5`.
- **use-after-return gcc 15 ловит по умолчанию** — `detect_stack_use_after_return` уже включён (в asm `cmp __asan_option_detect_stack_use_after_return` + `__asan_stack_malloc`).
- **ASan только в main ничего не видит**: инструментируется код, а не память. Запись в .so не проверяется, а красная зона ASan-аллокатора ещё и спрятала порчу (без ASan — падение glibc). Для чужих бинарников — valgrind: поймал ту же запись без пересборки.
- **Под valgrind порча кучи не роняет программу** (`lib_sum = 45`, exit 0) — у него свой malloc, но ошибку он печатает.
- **Без санитайзера heap overflow 8 байт за 16 — exit 0**: попали в чужой кусок кучи, тихо.
- **UBSan ×2.3 на сумме** — проверка `jo` на каждое сложение ломает векторизацию.
- **TSan**: гонка на `ready` (volatile ≠ атомарность). Без TSan 5/5 запусков — `data=42, done=1`, гонку не видно.
- **LSan** exit 23, ASan ловит ту же утечку сам (exit 1).
- **strict aliasing**: `-O2` → 5, `-fno-strict-aliasing` → 10.
- **`-fopt-info-vec`**: `add` — `loop versioned for vectorization because of possible aliasing` (51 строка asm), `add_r` — без версии (39).
- **`add_asm`**: `mov rax,rdi; add rsi,rax` против `lea rax,[rdi+rsi]` — asm мешает gcc выбрать `lea`.
- **volatile в asm**: без него два `rdtsc` всё равно остались (у asm есть выходы, используются), но gcc волен переставить/слить. `memory` clobber в `mem_clb` — тот же код, т.к. рядом нет обращений к памяти.
- **Первый замер rdtscp дал 7286 тиков** — прерывание/холодный старт. Минимум из 100 — стабильно ~24.
