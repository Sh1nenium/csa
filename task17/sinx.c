static inline float sin1(float x, int terms) {
    float v = x, t = x, q = -x * x;
    for (int k = 1; k <= terms; k++) {
        t *= q / (float)(2 * k * (2 * k + 1));
        v += t;
    }
    return v;
}

void sinx_scalar(int n, int terms, const float *x, float *result) {
    for (int i = 0; i < n; i++) result[i] = sin1(x[i], terms);
}

void sinx_omp(int n, int terms, const float *x, float *result) {
#pragma omp parallel for schedule(static)
    for (int i = 0; i < n; i++) result[i] = sin1(x[i], terms);
}

void sinx_unroll4(int n, int terms, const float *x, float *result) {
    int i = 0;
    for (; i + 4 <= n; i += 4) {
        float v0 = x[i], v1 = x[i + 1], v2 = x[i + 2], v3 = x[i + 3];
        float t0 = v0, t1 = v1, t2 = v2, t3 = v3;
        float q0 = -v0 * v0, q1 = -v1 * v1, q2 = -v2 * v2, q3 = -v3 * v3;
        for (int k = 1; k <= terms; k++) {
            float d = (float)(2 * k * (2 * k + 1));
            v0 += t0 *= q0 / d;
            v1 += t1 *= q1 / d;
            v2 += t2 *= q2 / d;
            v3 += t3 *= q3 / d;
        }
        result[i] = v0, result[i + 1] = v1, result[i + 2] = v2, result[i + 3] = v3;
    }
    for (; i < n; i++) result[i] = sin1(x[i], terms);
}
