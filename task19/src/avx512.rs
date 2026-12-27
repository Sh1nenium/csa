//! v4, упаковка + ядро(14x32) + потоки
use crate::huge::{HVec, zeros};
use crate::pool::{Pad, Pool, wait_zero};
use std::arch::x86_64::*;
use std::sync::atomic::{AtomicBool, AtomicU32, Ordering::*};

pub const MR: usize = 14;
pub const NR: usize = 32;

#[derive(Clone, Copy, Debug)]
pub struct Cfg {
    pub kc: usize,
    pub mc: usize,
    pub strassen: [usize; 2],
    pub par: usize,
}
impl Default for Cfg {
    fn default() -> Self {
        Cfg {
            kc: 512,
            mc: MR * 24,
            strassen: [usize::MAX; 2],
            par: 128,
        }
    }
}
impl Cfg {
    pub fn auto(threads: usize) -> Self {
        let from = if threads <= 3 { 1800 } else { 2500 };
        Cfg {
            strassen: [from, usize::MAX],
            ..Self::default()
        }
    }
}

/// s * матрица
#[derive(Clone, Copy)]
struct In {
    p: *const f32,
    s: f32,
}
/// fresh = писать, не прибавлять
#[derive(Clone, Copy)]
struct Out {
    p: *mut f32,
    s: f32,
    fresh: bool,
}

struct Step {
    m: usize,
    n: usize,
    pc: usize,
    kc: usize,
    lists: usize,
    pack_b: Pad<AtomicU32>,
    pack_left: Pad<AtomicU32>,
    calc_left: Pad<AtomicU32>,
    blocks: Vec<Pad<Block>>,
}
/// блок строк A, L2
struct Block {
    taken: AtomicBool,
    next: AtomicU32,
    r0: usize,
    r1: usize,
}
type Lists = (Vec<In>, Vec<In>, Vec<Out>);

struct Plan {
    ld: usize,
    prods: Vec<Lists>,
    steps: Vec<Step>,
}
unsafe impl Sync for Plan {}

#[derive(Clone, Copy)]
struct Ptr(*mut f32);
unsafe impl Sync for Ptr {}

pub struct Gemm {
    pool: Pool,
    pa: [HVec; 2],
    pb: [HVec; 2],
    pub cfg: Cfg,
}

impl Gemm {
    pub fn new(threads: usize, cfg: Cfg) -> Self {
        assert!(is_x86_feature_detected!("avx512f"), "нужен AVX-512");
        let e = || [zeros(0), zeros(0)];
        Gemm {
            pool: Pool::new(threads),
            pa: e(),
            pb: e(),
            cfg,
        }
    }

    pub fn mul(&mut self, n: usize, a: &[f32], b: &[f32], c: &mut [f32]) {
        assert!(a.len() == n * n && b.len() == n * n && c.len() == n * n);
        if n == 0 {
            return;
        }
        let threads = if n < self.cfg.par {
            1
        } else {
            self.pool.threads
        };
        let level = self
            .cfg
            .strassen
            .iter()
            .filter(|&&s| n >= s && (n % 2 == 0 || s == 0))
            .count();
        let plan = unsafe {
            Plan::new(
                n,
                a.as_ptr(),
                b.as_ptr(),
                c.as_mut_ptr(),
                level,
                threads,
                self.cfg,
            )
        };
        let need = |f: fn(&Step) -> usize| plan.steps.iter().map(f).max().unwrap_or(0);
        let (na, nb) = (
            need(|s| s.m.next_multiple_of(MR) * s.kc),
            need(|s| s.n.next_multiple_of(NR) * s.kc),
        );
        for i in 0..2 {
            if self.pa[i].len() < na {
                self.pa[i] = zeros(na);
            }
            if self.pb[i].len() < nb {
                self.pb[i] = zeros(nb);
            }
        }
        let pa = self.pa.each_mut().map(|v| Ptr(v.as_mut_ptr()));
        let pb = self.pb.each_mut().map(|v| Ptr(v.as_mut_ptr()));
        let work = |t: usize| unsafe { plan.worker(t, threads, &pa, &pb) };
        if threads == 1 {
            work(0)
        } else {
            self.pool.run(work)
        }
    }
}

/// Штрассен, блоки 11 12 21 22
const SA: [[i8; 4]; 7] = [
    [1, 0, 0, 1],
    [0, 0, 1, 1],
    [1, 0, 0, 0],
    [0, 0, 0, 1],
    [1, 1, 0, 0],
    [-1, 0, 1, 0],
    [0, 1, 0, -1],
];
const SB: [[i8; 4]; 7] = [
    [1, 0, 0, 1],
    [1, 0, 0, 0],
    [0, 1, 0, -1],
    [-1, 0, 1, 0],
    [0, 0, 0, 1],
    [1, 1, 0, 0],
    [0, 0, 1, 1],
];
const SC: [[i8; 4]; 7] = [
    [1, 0, 0, 1],
    [0, 0, 1, -1],
    [0, 1, 0, 1],
    [1, 0, 1, 0],
    [-1, 1, 0, 0],
    [0, 0, 0, 1],
    [1, 0, 0, 0],
];

impl Plan {
    unsafe fn new(
        n: usize,
        a: *const f32,
        b: *const f32,
        c: *mut f32,
        level: usize,
        threads: usize,
        cfg: Cfg,
    ) -> Plan {
        let mut p = Plan {
            ld: n,
            prods: vec![],
            steps: vec![],
        };
        let side = 1usize << level;
        let h = n / side;
        let at = |x: usize| {
            let (mut i, mut j) = (0, 0);
            for l in (0..level).rev() {
                let d = x >> (2 * l) & 3;
                i = 2 * i + d / 2;
                j = 2 * j + d % 2;
            }
            i * h * n + j * h
        };
        let coef = |m: &[[i8; 4]; 7], mut r: usize, mut x: usize| {
            let mut s = 1;
            for _ in 0..level {
                s *= m[r % 7][x & 3];
                r /= 7;
                x >>= 2;
            }
            s as f32
        };
        unsafe {
            let mut seen = [false; 16];
            for r in 0..7usize.pow(level as u32) {
                let mut l: Lists = (vec![], vec![], vec![]);
                for (x, seen) in seen.iter_mut().enumerate().take(side * side) {
                    let (sa, sb, sc) = (coef(&SA, r, x), coef(&SB, r, x), coef(&SC, r, x));
                    if sa != 0.0 {
                        l.0.push(In {
                            p: a.add(at(x)),
                            s: sa,
                        });
                    }
                    if sb != 0.0 {
                        l.1.push(In {
                            p: b.add(at(x)),
                            s: sb,
                        });
                    }
                    if sc != 0.0 {
                        l.2.push(Out {
                            p: c.add(at(x)),
                            s: sc,
                            fresh: !*seen,
                        });
                        *seen = true;
                    }
                }
                p.push(h, h, h, l, threads, cfg);
            }
            let (e, f) = (side * h, n - side * h);
            if f > 0 {
                let i = |p| vec![In { p, s: 1.0 }];
                let o = |p, fresh| vec![Out { p, s: 1.0, fresh }];
                p.push(
                    e,
                    f,
                    e,
                    (i(a.add(e)), i(b.add(e * n)), o(c, false)),
                    threads,
                    cfg,
                );
                p.push(
                    e,
                    n,
                    f,
                    (i(a), i(b.add(e)), o(c.add(e), true)),
                    threads,
                    cfg,
                );
                p.push(
                    f,
                    n,
                    n,
                    (i(a.add(e * n)), i(b), o(c.add(e * n), true)),
                    threads,
                    cfg,
                );
            }
        }
        p
    }

    fn push(&mut self, m: usize, k: usize, n: usize, l: Lists, threads: usize, cfg: Cfg) {
        if m == 0 || n == 0 {
            return;
        }
        let rows = m.div_ceil(MR);
        let nb = rows.div_ceil(cfg.mc / MR).max(threads.min(rows));
        let parts = k.div_ceil(cfg.kc);
        for q in 0..parts {
            let (pc, pe) = share(k, q, parts);
            let cols = n.div_ceil(NR);
            self.steps.push(Step {
                m,
                n,
                pc,
                kc: pe - pc,
                lists: self.prods.len(),
                pack_b: Pad::default(),
                pack_left: Pad(AtomicU32::new((cols + nb) as u32)),
                calc_left: Pad(AtomicU32::new((cols * nb) as u32)),
                blocks: (0..nb)
                    .map(|x| {
                        let (r0, r1) = share(rows, x, nb);
                        Pad(Block {
                            taken: AtomicBool::new(false),
                            next: AtomicU32::new(0),
                            r0,
                            r1,
                        })
                    })
                    .collect(),
            });
        }
        self.prods.push(l);
    }

    unsafe fn worker(&self, t: usize, threads: usize, pa: &[Ptr; 2], pb: &[Ptr; 2]) {
        for (i, s) in self.steps.iter().enumerate() {
            let (pa, pb) = (pa[i % 2].0, pb[i % 2].0);
            unsafe {
                self.pack(s, t, threads, pa, pb);
                wait_zero(&s.pack_left.0);
                if i > 0 {
                    wait_zero(&self.steps[i - 1].calc_left.0);
                }
                self.calc(s, t, threads, pa, pb);
            }
        }
        if let Some(s) = self.steps.last() {
            wait_zero(&s.calc_left.0);
        }
    }

    unsafe fn pack(&self, s: &Step, t: usize, threads: usize, pa: *mut f32, pb: *mut f32) {
        let (la, lb, _) = &self.prods[s.lists];
        let nb = s.blocks.len();
        let mut done = 0;
        let mut block = |x: usize| {
            let b = &s.blocks[x].0;
            if !b.taken.swap(true, Relaxed) {
                let (i0, i1) = (b.r0 * MR, (b.r1 * MR).min(s.m));
                unsafe {
                    pack_a(
                        pa.add(i0 * s.kc),
                        la,
                        i0 * self.ld + s.pc,
                        self.ld,
                        i1 - i0,
                        s.kc,
                    )
                };
                done += 1;
            }
        };
        (t..nb).step_by(threads).for_each(&mut block);
        let cols = s.n.div_ceil(NR);
        let mut bdone = 0;
        loop {
            let j = s.pack_b.0.fetch_add(2, Relaxed) as usize;
            if j >= cols {
                break;
            }
            for j in j..(j + 2).min(cols) {
                let w = NR.min(s.n - j * NR);
                unsafe {
                    pack_b(
                        pb.add(j * NR * s.kc),
                        lb,
                        s.pc * self.ld + j * NR,
                        self.ld,
                        s.kc,
                        w,
                    )
                };
                bdone += 1;
            }
        }
        (0..nb).for_each(&mut block);
        s.pack_left.0.fetch_sub(done + bdone, Release);
    }

    unsafe fn calc(&self, s: &Step, t: usize, threads: usize, pa: *mut f32, pb: *mut f32) {
        let lc = &self.prods[s.lists].2;
        let (nb, cols) = (s.blocks.len(), s.n.div_ceil(NR));
        let mut done = 0;
        let own = (t..nb).step_by(threads);
        let steal = (1..threads).flat_map(|d| ((t + d) % threads..nb).step_by(threads));
        for x in own.chain(steal) {
            let b = &s.blocks[x].0;
            loop {
                if b.next.load(Relaxed) as usize >= cols {
                    break;
                }
                let jj = b.next.fetch_add(1, Relaxed) as usize;
                if jj >= cols {
                    break;
                }
                let j = jj * NR;
                let w = NR.min(s.n - j);
                let mask = [mask16(w), mask16(w.saturating_sub(16))];
                for r in b.r0..b.r1 {
                    let off = r * MR * self.ld + j;
                    let next = if r + 1 < b.r1 {
                        off + MR * self.ld
                    } else {
                        b.r0 * MR * self.ld + j + NR
                    };
                    let h = MR.min(s.m - r * MR);
                    unsafe {
                        KERN[h](
                            s.kc,
                            pa.add(r * MR * s.kc),
                            pb.add(j * s.kc),
                            lc,
                            off,
                            next,
                            self.ld,
                            mask,
                            s.pc == 0,
                        )
                    };
                }
                done += 1;
            }
        }
        if done > 0 {
            s.calc_left.0.fetch_sub(done, Release);
        }
    }
}

fn share(total: usize, x: usize, parts: usize) -> (usize, usize) {
    (total * x / parts, total * (x + 1) / parts)
}

fn mask16(w: usize) -> __mmask16 {
    if w >= 16 { !0 } else { (1 << w) - 1 }
}

#[inline(always)]
unsafe fn load_sum(l: &[In], off: usize, m: __mmask16) -> __m512 {
    unsafe {
        let mut v = _mm512_maskz_loadu_ps(m, l[0].p.add(off));
        if l.len() > 1 || l[0].s != 1.0 {
            v = _mm512_mul_ps(v, _mm512_set1_ps(l[0].s));
            for t in &l[1..] {
                v = _mm512_fmadd_ps(
                    _mm512_maskz_loadu_ps(m, t.p.add(off)),
                    _mm512_set1_ps(t.s),
                    v,
                );
            }
        }
        v
    }
}

/// полоска B(32)
#[target_feature(enable = "avx512f")]
#[inline(never)]
unsafe fn pack_b(mut d: *mut f32, l: &[In], off: usize, ld: usize, kc: usize, w: usize) {
    unsafe {
        let (m0, m1) = (mask16(w), mask16(w.saturating_sub(16)));
        for p in 0..kc {
            let o = off + p * ld;
            for t in l {
                let q = t.p.wrapping_add(o + 12 * ld).cast::<i8>();
                _mm_prefetch::<_MM_HINT_T0>(q);
                _mm_prefetch::<_MM_HINT_T0>(q.wrapping_add(64));
            }
            _mm512_store_ps(d, load_sum(l, o, m0));
            _mm512_store_ps(
                d.add(16),
                if m1 == 0 {
                    _mm512_setzero_ps()
                } else {
                    load_sum(l, o + 16, m1)
                },
            );
            d = d.add(NR);
        }
    }
}

/// полоска A(14)
#[target_feature(enable = "avx512f")]
#[inline(never)]
unsafe fn pack_a(mut d: *mut f32, l: &[In], off: usize, ld: usize, m: usize, kc: usize) {
    unsafe {
        for i in (0..m).step_by(MR) {
            let h = MR.min(m - i);
            for p in (0..kc).step_by(16) {
                let w = 16.min(kc - p);
                let mut r = [_mm512_setzero_ps(); 16];
                for (q, x) in r.iter_mut().enumerate().take(h) {
                    *x = load_sum(l, off + (i + q) * ld + p, mask16(w));
                }
                transpose16(&mut r);
                for (q, x) in r[..w].iter().enumerate() {
                    if p + q + 1 < kc {
                        _mm512_storeu_ps(d, *x);
                    } else {
                        _mm512_mask_storeu_ps(d, (1 << MR) - 1, *x);
                    }
                    d = d.add(MR);
                }
            }
        }
    }
}

#[inline]
#[target_feature(enable = "avx512f")]
fn transpose16(r: &mut [__m512; 16]) {
    let mut t = *r;
    for i in 0..8 {
        t[2 * i] = _mm512_unpacklo_ps(r[2 * i], r[2 * i + 1]);
        t[2 * i + 1] = _mm512_unpackhi_ps(r[2 * i], r[2 * i + 1]);
    }
    let d = |x: __m512, y: __m512, hi: bool| {
        let (x, y) = (_mm512_castps_pd(x), _mm512_castps_pd(y));
        _mm512_castpd_ps(if hi {
            _mm512_unpackhi_pd(x, y)
        } else {
            _mm512_unpacklo_pd(x, y)
        })
    };
    for i in 0..4 {
        r[4 * i] = d(t[4 * i], t[4 * i + 2], false);
        r[4 * i + 1] = d(t[4 * i], t[4 * i + 2], true);
        r[4 * i + 2] = d(t[4 * i + 1], t[4 * i + 3], false);
        r[4 * i + 3] = d(t[4 * i + 1], t[4 * i + 3], true);
    }
    for i in 0..4 {
        t[i] = _mm512_shuffle_f32x4::<0x88>(r[i], r[4 + i]);
        t[4 + i] = _mm512_shuffle_f32x4::<0xdd>(r[i], r[4 + i]);
        t[8 + i] = _mm512_shuffle_f32x4::<0x88>(r[8 + i], r[12 + i]);
        t[12 + i] = _mm512_shuffle_f32x4::<0xdd>(r[8 + i], r[12 + i]);
    }
    for i in 0..4 {
        r[i] = _mm512_shuffle_f32x4::<0x88>(t[i], t[8 + i]);
        r[4 + i] = _mm512_shuffle_f32x4::<0x88>(t[4 + i], t[12 + i]);
        r[8 + i] = _mm512_shuffle_f32x4::<0xdd>(t[i], t[8 + i]);
        r[12 + i] = _mm512_shuffle_f32x4::<0xdd>(t[4 + i], t[12 + i]);
    }
}

type Kern =
    unsafe fn(usize, *const f32, *const f32, &[Out], usize, usize, usize, [__mmask16; 2], bool);
/// ядро на каждую высоту(1..14)
static KERN: [Kern; MR + 1] = [
    kern::<0>, kern::<1>, kern::<2>, kern::<3>, kern::<4>, kern::<5>, kern::<6>, kern::<7>,
    kern::<8>, kern::<9>, kern::<10>, kern::<11>, kern::<12>, kern::<13>, kern::<14>,
];

const UNROLL: usize = 8;

#[inline(always)]
unsafe fn step<const M: usize>(s: &mut [[__m512; 2]; M], a: *const f32, b: *const f32) {
    unsafe {
        let b0 = _mm512_load_ps(b);
        let b1 = _mm512_load_ps(b.add(16));
        for (i, r) in s.iter_mut().enumerate() {
            let x = _mm512_set1_ps(*a.add(i));
            r[0] = _mm512_fmadd_ps(x, b0, r[0]);
            r[1] = _mm512_fmadd_ps(x, b1, r[1]);
        }
    }
}

/// ядро(14x32) + FMA
#[target_feature(enable = "avx512f")]
#[allow(clippy::too_many_arguments)]
unsafe fn kern<const M: usize>(
    kc: usize,
    mut a: *const f32,
    mut b: *const f32,
    outs: &[Out],
    off: usize,
    next: usize,
    ld: usize,
    m: [__mmask16; 2],
    first: bool,
) {
    unsafe {
        let mut s = [[_mm512_setzero_ps(); 2]; M];
        let blocks = kc / UNROLL;
        for q in 0..blocks {
            if q < 2 * MR {
                for o in outs {
                    let p = o.p.wrapping_add(next + (q >> 1) * ld + (q & 1) * 16);
                    _mm_prefetch::<_MM_HINT_ET0>(p.cast::<i8>());
                }
            }
            for u in 0..UNROLL {
                step(&mut s, a.add(u * MR), b.add(u * NR));
            }
            a = a.add(UNROLL * MR);
            b = b.add(UNROLL * NR);
        }
        for u in 0..kc % UNROLL {
            step(&mut s, a.add(u * MR), b.add(u * NR));
        }
        for o in outs {
            let g = _mm512_set1_ps(o.s);
            for (i, r) in s.iter().enumerate() {
                for q in 0..2 {
                    let p = o.p.wrapping_add(off + i * ld + 16 * q);
                    let v = if first && o.fresh {
                        _mm512_mul_ps(r[q], g)
                    } else {
                        _mm512_fmadd_ps(r[q], g, _mm512_maskz_loadu_ps(m[q], p))
                    };
                    _mm512_mask_storeu_ps(p, m[q], v);
                }
            }
        }
    }
}

/// для kernbench
pub fn kern_bench(kc: usize, slivers: usize, fd: i32) -> f64 {
    let (a, b, mut c) = (
        zeros(MR * kc * slivers + 16),
        zeros(NR * kc),
        zeros(MR * NR * slivers),
    );
    let o = [Out {
        p: c.as_mut_ptr(),
        s: 1.0,
        fresh: false,
    }];
    let mut best = 0f64;
    for _ in 0..200 {
        let c0 = crate::util::cycles_read(fd);
        for s in 0..slivers {
            unsafe {
                kern::<MR>(
                    kc,
                    a.as_ptr().add(s * MR * kc),
                    b.as_ptr(),
                    &o,
                    s * MR * NR,
                    (s + 1) * MR * NR,
                    NR,
                    [!0; 2],
                    false,
                )
            }
        }
        best = best
            .max((2 * MR * NR * kc * slivers) as f64 / (crate::util::cycles_read(fd) - c0) as f64);
    }
    best
}
