//! cargo bench
//! cargo bench -- ladder | one | all | threads
//! OPENBLAS=/путь/libopenblas.so.0 cargo bench
use criterion::{
    AxisScale, BenchmarkId, Criterion, PlotConfiguration, SamplingMode, Throughput,
    criterion_group, criterion_main, measurement::WallTime,
};
use sgemm::{
    avx2::v3_avx2,
    avx512::{Cfg, Gemm},
    huge::zeros,
    naive::*,
    util::random,
};
use std::time::Duration;

#[rustfmt::skip]
type Sgemm = unsafe extern "C" fn(i32, i32, i32, i32, i32, i32, f32, *const f32, i32, *const f32, i32, f32, *mut f32, i32);
type SetThreads = unsafe extern "C" fn(i32);
type Mul<'a> = dyn FnMut(&[f32], &[f32], &mut [f32]) + 'a;

fn openblas() -> Option<(Sgemm, SetThreads)> {
    let p = std::ffi::CString::new(std::env::var("OPENBLAS").ok()?).ok()?;
    unsafe {
        let h = libc::dlopen(p.as_ptr(), libc::RTLD_NOW);
        assert!(!h.is_null(), "OpenBLAS не загрузился");
        let f = libc::dlsym(h, c"cblas_sgemm".as_ptr());
        let t = libc::dlsym(h, c"openblas_set_num_threads".as_ptr());
        assert!(!f.is_null() && !t.is_null());
        Some((
            std::mem::transmute::<*mut libc::c_void, Sgemm>(f),
            std::mem::transmute::<*mut libc::c_void, SetThreads>(t),
        ))
    }
}

fn gemm_crate(n: usize, a: &[f32], b: &[f32], c: &mut [f32], t: usize) {
    let p = if t == 1 {
        gemm::Parallelism::None
    } else {
        gemm::Parallelism::Rayon(t)
    };
    let s = n as isize;
    unsafe {
        gemm::gemm(
            n,
            n,
            n,
            c.as_mut_ptr(),
            1,
            s,
            false,
            a.as_ptr(),
            1,
            s,
            b.as_ptr(),
            1,
            s,
            0.0,
            1.0,
            false,
            false,
            false,
            p,
        )
    }
}

const OFF: usize = usize::MAX;
fn plain() -> Cfg {
    Cfg {
        strassen: [OFF, OFF],
        ..Cfg::default()
    }
}
fn strassen() -> Cfg {
    Cfg {
        strassen: [0, OFF],
        ..Cfg::default()
    }
}

fn benches(cr: &mut Criterion) {
    // чужие пулы раньше своего
    let blas = openblas();
    {
        let (a, b, mut c) = (random(1 << 18, 1), random(1 << 18, 2), zeros(1 << 18));
        gemm_crate(512, &a, &b, &mut c, 6);
        if let Some((f, t)) = blas {
            unsafe {
                t(6);
                f(
                    101,
                    111,
                    111,
                    512,
                    512,
                    512,
                    1.0,
                    a.as_ptr(),
                    512,
                    b.as_ptr(),
                    512,
                    0.0,
                    c.as_mut_ptr(),
                    512,
                );
            }
        }
    }
    let group = |cr: &mut Criterion,
                 name: &str,
                 f: &mut dyn FnMut(&mut criterion::BenchmarkGroup<'_, WallTime>)| {
        let mut g = cr.benchmark_group(name);
        g.sampling_mode(SamplingMode::Flat)
            .sample_size(10)
            .nresamples(10_000)
            .warm_up_time(Duration::from_millis(300))
            .measurement_time(Duration::from_millis(1000));
        f(&mut g);
        g.finish();
    };
    let flop = |n: usize| Throughput::Elements(2 * (n as u64).pow(3)); // Gelem/s = GFLOPS

    let mut one = Gemm::new(1, plain());
    let mut one_s = Gemm::new(1, strassen());
    let mut all = Gemm::new(6, plain());
    let mut all_s = Gemm::new(6, strassen());

    group(cr, "ladder", &mut |g| {
        g.plot_config(PlotConfiguration::default().summary_scale(AxisScale::Logarithmic));
        for n in [64, 128, 256, 512, 1000, 1920] {
            let (a, b, mut c) = (random(n * n, 1), random(n * n, 2), zeros(n * n));
            g.throughput(flop(n));
            let mut go = |name: &str, max: usize, f: &mut Mul<'_>| {
                if n <= max {
                    g.bench_function(BenchmarkId::new(name, n), |x| x.iter(|| f(&a, &b, &mut c)));
                }
            };
            go("0 ijk", 512, &mut |a, b, c| v0_ijk(n, a, b, c));
            go("1 ikj", 1000, &mut |a, b, c| v1_ikj(n, a, b, c));
            go("2 blocked", 1000, &mut |a, b, c| v2_blocked(n, a, b, c));
            go("3 avx2 6x16", OFF, &mut |a, b, c| v3_avx2(n, a, b, c));
            go("4 avx512 14x32", OFF, &mut |a, b, c| one.mul(n, a, b, c));
            go("5 avx512 x6", OFF, &mut |a, b, c| all.mul(n, a, b, c));
        }
    });

    let n = 1920;
    let (a, b, mut c) = (random(n * n, 1), random(n * n, 2), zeros(n * n));
    let s = n as isize;
    for (name, t) in [("one", 1), ("all", 6)] {
        group(cr, &format!("{name}_1920"), &mut |g| {
            g.throughput(flop(n));
            let (p, q) = if t == 1 {
                (&mut one, &mut one_s)
            } else {
                (&mut all, &mut all_s)
            };
            g.bench_function("ours", |x| x.iter(|| p.mul(n, &a, &b, &mut c)));
            g.bench_function("ours + strassen", |x| x.iter(|| q.mul(n, &a, &b, &mut c)));
            g.bench_function("gemm crate", |x| {
                x.iter(|| gemm_crate(n, &a, &b, &mut c, t))
            });
            if t == 1 {
                g.bench_function("matrixmultiply crate", |x| {
                    x.iter(|| unsafe {
                        matrixmultiply::sgemm(
                            n,
                            n,
                            n,
                            1.0,
                            a.as_ptr(),
                            s,
                            1,
                            b.as_ptr(),
                            s,
                            1,
                            0.0,
                            c.as_mut_ptr(),
                            s,
                            1,
                        )
                    })
                });
            }
            if let Some((f, set)) = blas {
                unsafe { set(t as i32) };
                let m = n as i32;
                g.bench_function("OpenBLAS", |x| {
                    x.iter(|| unsafe {
                        f(
                            101,
                            111,
                            111,
                            m,
                            m,
                            m,
                            1.0,
                            a.as_ptr(),
                            m,
                            b.as_ptr(),
                            m,
                            0.0,
                            c.as_mut_ptr(),
                            m,
                        )
                    })
                });
            }
        });
    }

    group(cr, "threads_1920", &mut |g| {
        g.throughput(flop(n));
        for t in [1, 2, 3, 4, 5, 6, 12] {
            let mut m = Gemm::new(t, plain());
            g.bench_with_input(BenchmarkId::new("avx512", t), &t, |x, _| {
                x.iter(|| m.mul(n, &a, &b, &mut c))
            });
        }
    });
}

criterion_group!(g, benches);
criterion_main!(g);
