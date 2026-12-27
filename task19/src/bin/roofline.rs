//! скорость памяти + такты наивных версий
use sgemm::{huge::zeros, naive::*, pool::Pool, util::*};
use std::arch::x86_64::*;
use std::time::Instant;

const N: usize = 96 << 20;

#[target_feature(enable = "avx512f")]
fn read(x: &[f32]) -> f32 {
    let mut s = [_mm512_setzero_ps(); 8];
    for c in x.as_chunks::<128>().0 {
        for (i, s) in s.iter_mut().enumerate() {
            *s = _mm512_add_ps(*s, unsafe { _mm512_loadu_ps(c.as_ptr().add(16 * i)) });
        }
    }
    s.iter().map(|&v| _mm512_reduce_add_ps(v)).sum()
}

fn update(x: &mut [f32]) {
    x.iter_mut().for_each(|v| *v = *v * 0.5 + 1.0);
}

fn main() {
    let mut x = zeros(N);
    x.fill(1.0);
    let p = x.as_mut_ptr() as usize;
    println!("потоков  чтение ГБ/с  чтение+запись ГБ/с");
    for t in [1, 2, 4, 6] {
        let mut pool = Pool::new(t);
        let mut r = [vec![], vec![]];
        for _ in 0..9 {
            for (k, r) in r.iter_mut().enumerate() {
                let t0 = Instant::now();
                pool.run(|i| {
                    let w = N / t / 128 * 128;
                    let s =
                        unsafe { std::slice::from_raw_parts_mut((p as *mut f32).add(i * w), w) };
                    if k == 0 {
                        std::hint::black_box(unsafe { read(s) });
                    } else {
                        update(s);
                    }
                });
                r.push((4 * N * (k + 1)) as f64 / t0.elapsed().as_secs_f64() / 1e9);
            }
        }
        r.iter_mut().for_each(|r| r.sort_by(f64::total_cmp));
        println!("{t:>7} {:>12.1} {:>19.1}", r[0][4], r[1][4]);
    }
    let fd = cycles_open();
    println!("\n    n  ijk оп/такт  ikj оп/такт");
    for n in [32, 64, 128, 256, 512, 1000] {
        let (a, b, mut c) = (random(n * n, 1), random(n * n, 2), vec![0f32; n * n]);
        let mut go = |f: fn(usize, &[f32], &[f32], &mut [f32])| {
            let k = (20_000_000 / n.pow(3)).max(1);
            f(n, &a, &b, &mut c);
            let c0 = cycles_read(fd);
            (0..k).for_each(|_| f(n, &a, &b, &mut c));
            (2 * k * n.pow(3)) as f64 / (cycles_read(fd) - c0) as f64
        };
        println!("{n:>5} {:>12.2} {:>12.2}", go(v0_ijk), go(v1_ikj));
    }
}
