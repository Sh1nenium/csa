//! v3, упаковка + AVX2
use crate::huge::zeros;
use std::arch::x86_64::*;

const MR: usize = 6;
const NR: usize = 16;
const KC: usize = 256;
const MC: usize = 72;

pub fn v3_avx2(n: usize, a: &[f32], b: &[f32], c: &mut [f32]) {
    assert!(is_x86_feature_detected!("avx2") && is_x86_feature_detected!("fma"));
    assert!(a.len() == n * n && b.len() == n * n && c.len() == n * n);
    c.fill(0.0);
    let mut pb = zeros(KC * n.next_multiple_of(NR));
    let mut pa = zeros(KC * MC);
    let mut tmp = [0f32; MR * NR];
    for pc in (0..n).step_by(KC) {
        let kc = KC.min(n - pc);
        for (j, sl) in (0..n).step_by(NR).zip(pb.chunks_exact_mut(NR * kc)) {
            let w = NR.min(n - j);
            for (p, row) in sl.as_chunks_mut::<NR>().0.iter_mut().enumerate() {
                let s = (pc + p) * n + j;
                row[..w].copy_from_slice(&b[s..s + w]);
                row[w..].fill(0.0);
            }
        }
        for ic in (0..n).step_by(MC) {
            let mc = MC.min(n - ic);
            for (i, sl) in (0..mc).step_by(MR).zip(pa.chunks_exact_mut(MR * kc)) {
                for (p, col) in sl.as_chunks_mut::<MR>().0.iter_mut().enumerate() {
                    for (r, x) in col.iter_mut().enumerate() {
                        *x = if i + r < mc {
                            a[(ic + i + r) * n + pc + p]
                        } else {
                            0.0
                        };
                    }
                }
            }
            for (j, sb) in (0..n).step_by(NR).zip(pb.chunks_exact(NR * kc)) {
                for (i, sa) in (0..mc).step_by(MR).zip(pa.chunks_exact(MR * kc)) {
                    let (h, w) = (MR.min(mc - i), NR.min(n - j));
                    let at = (ic + i) * n + j;
                    if h == MR && w == NR {
                        unsafe { kern(kc, sa.as_ptr(), sb.as_ptr(), c.as_mut_ptr().add(at), n) }
                    } else {
                        tmp.fill(0.0);
                        unsafe { kern(kc, sa.as_ptr(), sb.as_ptr(), tmp.as_mut_ptr(), NR) }
                        for r in 0..h {
                            for q in 0..w {
                                c[at + r * n + q] += tmp[r * NR + q];
                            }
                        }
                    }
                }
            }
        }
    }
}

/// ядро(6x16) + FMA
#[target_feature(enable = "avx2,fma")]
unsafe fn kern(kc: usize, mut a: *const f32, mut b: *const f32, c: *mut f32, ldc: usize) {
    unsafe {
        let mut s = [[_mm256_setzero_ps(); 2]; MR];
        for _ in 0..kc {
            let b0 = _mm256_loadu_ps(b);
            let b1 = _mm256_loadu_ps(b.add(8));
            for (i, r) in s.iter_mut().enumerate() {
                let x = _mm256_broadcast_ss(&*a.add(i));
                r[0] = _mm256_fmadd_ps(x, b0, r[0]);
                r[1] = _mm256_fmadd_ps(x, b1, r[1]);
            }
            a = a.add(MR);
            b = b.add(NR);
        }
        for (i, r) in s.iter().enumerate() {
            let p = c.add(i * ldc);
            _mm256_storeu_ps(p, _mm256_add_ps(_mm256_loadu_ps(p), r[0]));
            _mm256_storeu_ps(p.add(8), _mm256_add_ps(_mm256_loadu_ps(p.add(8)), r[1]));
        }
    }
}
