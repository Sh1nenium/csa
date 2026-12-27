/// v0, ijk
pub fn v0_ijk(n: usize, a: &[f32], b: &[f32], c: &mut [f32]) {
    for i in 0..n {
        for j in 0..n {
            let mut s = 0.0;
            for k in 0..n {
                s += a[i * n + k] * b[k * n + j];
            }
            c[i * n + j] = s;
        }
    }
}

/// v1, ikj
pub fn v1_ikj(n: usize, a: &[f32], b: &[f32], c: &mut [f32]) {
    c.fill(0.0);
    for (ci, ai) in c.chunks_exact_mut(n).zip(a.chunks_exact(n)) {
        for (&aik, bk) in ai.iter().zip(b.chunks_exact(n)) {
            for (x, &y) in ci.iter_mut().zip(bk) {
                *x += aik * y;
            }
        }
    }
}

/// v2, блок(64x1024) + FMA
pub fn v2_blocked(n: usize, a: &[f32], b: &[f32], c: &mut [f32]) {
    const KB: usize = 64;
    const JB: usize = 1024;
    c.fill(0.0);
    for jj in (0..n).step_by(JB) {
        let je = (jj + JB).min(n);
        for kk in (0..n).step_by(KB) {
            let ke = (kk + KB).min(n);
            for i in 0..n {
                let ci = &mut c[i * n + jj..i * n + je];
                for k in kk..ke {
                    let aik = a[i * n + k];
                    for (x, &y) in ci.iter_mut().zip(&b[k * n + jj..k * n + je]) {
                        *x = aik.mul_add(y, *x);
                    }
                }
            }
        }
    }
}
