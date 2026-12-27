//! проверка с эталоном f64
use sgemm::{
    avx2,
    avx512::{Cfg, Gemm},
    naive,
    util::*,
};

/// рядом закрытая страница
struct Guard(*mut f32, usize);
impl Guard {
    fn new(n: usize, at_end: bool, src: &[f32]) -> Self {
        let bytes = (n * 4).next_multiple_of(4096);
        unsafe {
            let p = libc::mmap(
                std::ptr::null_mut(),
                bytes + 8192,
                libc::PROT_NONE,
                libc::MAP_PRIVATE | libc::MAP_ANONYMOUS,
                -1,
                0,
            );
            assert!(p != libc::MAP_FAILED);
            let p = p.cast::<u8>().add(4096);
            assert_eq!(
                libc::mprotect(p.cast(), bytes, libc::PROT_READ | libc::PROT_WRITE),
                0
            );
            let q = if at_end { p.add(bytes - n * 4) } else { p }.cast::<f32>();
            for (i, x) in src.iter().enumerate() {
                q.add(i).write(*x);
            }
            Guard(q, n)
        }
    }
    fn s(&self) -> &[f32] {
        unsafe { std::slice::from_raw_parts(self.0, self.1) }
    }
    #[allow(clippy::mut_from_ref)]
    fn m(&self) -> &mut [f32] {
        unsafe { std::slice::from_raw_parts_mut(self.0, self.1) }
    }
}

type Mul<'a> = dyn FnMut(&[f32], &[f32], &mut [f32]) + 'a;

fn main() {
    let only: Vec<usize> = std::env::args()
        .skip(1)
        .filter_map(|x| x.parse().ok())
        .collect();
    let full = only.is_empty();
    let sizes = if full {
        vec![
            1, 2, 7, 13, 14, 15, 31, 32, 33, 64, 100, 257, 385, 1000, 1023, 1025, 1920,
        ]
    } else {
        only
    };
    let cpus = std::thread::available_parallelism().unwrap().get();
    let s = |l: usize| Cfg {
        strassen: [
            if l > 0 { 0 } else { usize::MAX },
            if l > 1 { 0 } else { usize::MAX },
        ],
        par: 0,
        ..Cfg::default()
    };
    let mut g: Vec<(String, Gemm)> = Vec::new();
    for t in [1, 5, 6, cpus] {
        for l in 0..3 {
            g.push((format!("avx512 t={t} strassen={l}"), Gemm::new(t, s(l))));
        }
    }
    g.push(("avx512 как в run.sh".into(), Gemm::new(6, Cfg::auto(6))));
    let mut bad = 0;
    println!(
        "{:>5} {:>10} {:>10} {:>10}",
        "n", "naive", "avx2", "avx512 max"
    );
    for n in sizes {
        for end in [true, false] {
            let (a, b) = (random(n * n, 1 + n as u64), random(n * n, 77 + n as u64));
            let r = reference(n, &a, &b);
            let (ga, gb) = (Guard::new(n * n, end, &a), Guard::new(n * n, end, &b));
            let junk = vec![f32::NAN; n * n]; // мусор в C
            let mut run = |f: &mut Mul<'_>, name: &str| {
                let c = Guard::new(n * n, end, &junk);
                f(ga.s(), gb.s(), c.m());
                let e = rel_err(c.s(), &r);
                let ok = e <= 1e-4; // NaN тоже ошибка
                if !ok {
                    println!("ОШИБКА n={n} {name}: {e:e}");
                    bad += 1;
                }
                e
            };
            let mut e0 = f64::NAN;
            if n <= 400 {
                e0 = run(&mut |a, b, c| naive::v0_ijk(n, a, b, c), "naive");
                run(&mut |a, b, c| naive::v1_ikj(n, a, b, c), "ikj");
                run(&mut |a, b, c| naive::v2_blocked(n, a, b, c), "blocked");
            }
            let e1 = run(&mut |a, b, c| avx2::v3_avx2(n, a, b, c), "avx2");
            let e2 = g
                .iter_mut()
                .map(|(s, g)| run(&mut |a, b, c| g.mul(n, a, b, c), s))
                .fold(0.0, f64::max);
            if end {
                println!("{n:>5} {e0:>10.1e} {e1:>10.1e} {e2:>10.1e}");
            }
            assert!(ga.s() == &a[..] && gb.s() == &b[..], "входы изменились");
        }
    }
    if full {
        for n in [1, 7, 64, 257, 1000] {
            let b = random(n * n, 5);
            let z = vec![0f32; n * n];
            let mut id = z.clone();
            (0..n).for_each(|i| id[i * n + i] = 1.0);
            for (s, g) in &mut g {
                let mut c = vec![f32::NAN; n * n];
                g.mul(n, &z, &b, &mut c);
                let zero = c.iter().all(|&x| x == 0.0);
                g.mul(n, &id, &b, &mut c);
                let e = rel_err(&c, &b.iter().map(|&x| x as f64).collect::<Vec<_>>());
                let ok = zero && e <= 1e-6;
                if !ok {
                    println!("ОШИБКА спец. n={n} {s}: нули {zero}, единичная {e:e}");
                    bad += 1;
                }
            }
        }
    }
    println!(
        "{}",
        if bad == 0 {
            "всё верно"
        } else {
            "ЕСТЬ ОШИБКИ"
        }
    );
    std::process::exit((bad > 0) as i32);
}
