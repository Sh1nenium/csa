#include <stddef.h>
#include <stdint.h>
typedef size_t count_fn(const int32_t *, size_t, int32_t);
typedef size_t compress_fn(const int32_t *, size_t, int32_t, int32_t *);
typedef int32_t argmin_fn(const int32_t *, size_t);
count_fn count_lt_scalar, count_lt_avx2, count_lt_avx512;
compress_fn compress_lt_scalar, compress_lt_branchless, compress_lt_bits, compress_lt_avx2, compress_lt_avx512;
argmin_fn argmin_scalar, argmin_avx2;
