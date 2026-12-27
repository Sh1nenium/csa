//! пик FMA без памяти
use sgemm::pool::Pool;
use std::arch::{asm, x86_64::*};
use std::time::Instant;

const IT: u64 = 60_000_000;

fn fma512() {
    unsafe {
        let x = _mm512_set1_ps(0.5);
        asm!("2:",
            "vfmadd231ps {a}, {x}, {x}", "vfmadd231ps {b}, {x}, {x}", "vfmadd231ps {c}, {x}, {x}", "vfmadd231ps {d}, {x}, {x}",
            "vfmadd231ps {e}, {x}, {x}", "vfmadd231ps {f}, {x}, {x}", "vfmadd231ps {g}, {x}, {x}", "vfmadd231ps {h}, {x}, {x}",
            "dec {n}", "jnz 2b",
            x = in(zmm_reg) x, n = inout(reg) IT => _,
            a = out(zmm_reg) _, b = out(zmm_reg) _, c = out(zmm_reg) _, d = out(zmm_reg) _,
            e = out(zmm_reg) _, f = out(zmm_reg) _, g = out(zmm_reg) _, h = out(zmm_reg) _);
    }
}
fn fma256() {
    unsafe {
        let x = _mm256_set1_ps(0.5);
        asm!("2:",
            "vfmadd231ps {a}, {x}, {x}", "vfmadd231ps {b}, {x}, {x}", "vfmadd231ps {c}, {x}, {x}", "vfmadd231ps {d}, {x}, {x}",
            "vfmadd231ps {e}, {x}, {x}", "vfmadd231ps {f}, {x}, {x}", "vfmadd231ps {g}, {x}, {x}", "vfmadd231ps {h}, {x}, {x}",
            "dec {n}", "jnz 2b",
            x = in(ymm_reg) x, n = inout(reg) IT => _,
            a = out(ymm_reg) _, b = out(ymm_reg) _, c = out(ymm_reg) _, d = out(ymm_reg) _,
            e = out(ymm_reg) _, f = out(ymm_reg) _, g = out(ymm_reg) _, h = out(ymm_reg) _);
    }
}

fn main() {
    println!("потоков  AVX2 GFLOPS  AVX-512 GFLOPS");
    for t in [1, 2, 3, 4, 5, 6, 12] {
        let mut p = Pool::new(t);
        let mut best = [0f64; 2];
        for _ in 0..5 {
            for (i, (f, w)) in [(fma256 as fn(), 8), (fma512, 16)].into_iter().enumerate() {
                let t0 = Instant::now();
                p.run(|_| f());
                let g = (IT * 8 * 2 * w * t as u64) as f64 / t0.elapsed().as_secs_f64() / 1e9;
                best[i] = best[i].max(g);
            }
        }
        println!("{t:>7}  {:>11.0}  {:>14.0}", best[0], best[1]);
    }
}
