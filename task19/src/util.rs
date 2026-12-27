use crate::huge::{HVec, zeros};

/// [-1, 1), xorshift64
pub fn random(n: usize, mut s: u64) -> HVec {
    let mut v = zeros(n);
    for x in v.iter_mut() {
        s ^= s << 13;
        s ^= s >> 7;
        s ^= s << 17;
        *x = (s >> 40) as f32 / (1u64 << 23) as f32 - 1.0;
    }
    v
}

/// эталон, f64
pub fn reference(n: usize, a: &[f32], b: &[f32]) -> Vec<f64> {
    let mut c = vec![0f64; n * n];
    let t = std::thread::available_parallelism().map_or(1, |x| x.get());
    let rows = n.div_ceil(t);
    std::thread::scope(|s| {
        for (cc, aa) in c.chunks_mut(rows * n).zip(a.chunks(rows * n)) {
            s.spawn(move || {
                for (ci, ai) in cc.chunks_exact_mut(n).zip(aa.chunks_exact(n)) {
                    for (&x, bk) in ai.iter().zip(b.chunks_exact(n)) {
                        for (y, &z) in ci.iter_mut().zip(bk) {
                            *y += x as f64 * z as f64;
                        }
                    }
                }
            });
        }
    });
    c
}

/// ошибка Фробениуса
pub fn rel_err(c: &[f32], r: &[f64]) -> f64 {
    let (mut d, mut s) = (0.0, 0.0);
    for (&x, &y) in c.iter().zip(r) {
        d += (x as f64 - y).powi(2);
        s += y * y;
    }
    if s == 0.0 { d.sqrt() } else { (d / s).sqrt() }
}

/// такты, perf
pub fn cycles_open() -> i32 {
    let mut a = [0u8; 128];
    a[4..8].copy_from_slice(&128u32.to_le_bytes());
    let flags = 1u64 << 1 | 1 << 5 | 1 << 6; // inherit, без ядра ОС
    a[40..48].copy_from_slice(&flags.to_le_bytes());
    unsafe { libc::syscall(libc::SYS_perf_event_open, a.as_ptr(), 0, -1, -1, 0) as i32 }
}
pub fn cycles_read(fd: i32) -> u64 {
    let mut x = 0u64;
    let r = unsafe { libc::read(fd, (&raw mut x).cast(), 8) };
    if r == 8 { x } else { 0 }
}
