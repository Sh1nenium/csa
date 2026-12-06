#include <cstdio>
__attribute__((noinline)) int half(int x) { return x / 2; }
__attribute__((noinline)) int half_assume(int x) { [[assume(x >= 0)]]; return x / 2; }
int main() { std::printf("half(-1) = %d, half_assume(-1) = %d\n", half(-1), half_assume(-1)); }
