/* k адресов с шагом S, обход по кругу цепочкой указателей. ./assoc S → "S k такты" */
#include <stdio.h>
#include <stdlib.h>
#include "freq.h"

int main(int argc, char **argv) {
    size_t S = argc > 1 ? (size_t)atol(argv[1]) : 4096;
    static const int ks[] = {1,2,4,6,8,10,11,12,13,14,15,16,18,20,24,28,32,48,64,
                             128,192,256,288,320,352,384,448,512};
    char *buf = aligned_alloc(4096, 520 * S);
    double f = ghz();
    for (unsigned q = 0; q < sizeof ks / sizeof *ks; q++) {
        int k = ks[q];
        for (int j = 0; j < k; j++)                   /* узел j → узел j+1, последний → 0 */
            *(void **)(buf + j * S) = buf + (size_t)((j + 1) % k) * S;
        void *x = buf;
        long steps = 20000000;
        double best = 1e30;
        for (int r = 0; r < 3; r++) {
            double t0 = now();
            for (long s = 0; s < steps; s++) x = *(void **)x;
            double t = now() - t0;
            if (t < best) best = t;
        }
        printf("%zu %d %.2f\n", S, k, best * 1e9 / steps * f + (x == NULL));
    }
    return 0;
}
