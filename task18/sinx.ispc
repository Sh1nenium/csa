static inline float sin1(float x, uniform int terms) {
    float v = x, t = x, q = -x * x;
    for (uniform int k = 1; k <= terms; k++) {
        t *= q / (uniform float)(2 * k * (2 * k + 1));
        v += t;
    }
    return v;
}

export void sinx_foreach(uniform int n, uniform int terms, const uniform float x[], uniform float result[]) {
    foreach (i = 0 ... n) result[i] = sin1(x[i], terms);
}

export void sinx_interleaved(uniform int n, uniform int terms, const uniform float x[], uniform float result[]) {
    for (uniform int b = 0; b < n; b += programCount) {
        int i = b + programIndex;
        if (i < n) result[i] = sin1(x[i], terms);
    }
}

export void sinx_blocked(uniform int n, uniform int terms, const uniform float x[], uniform float result[]) {
    uniform int len = (n + programCount - 1) / programCount;
    for (uniform int j = 0; j < len; j++) {
        int i = programIndex * len + j;
        if (i < n) result[i] = sin1(x[i], terms);
    }
}
