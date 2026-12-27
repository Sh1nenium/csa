//! потоки на ядрах, спин + futex
use std::cell::UnsafeCell;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, AtomicU32, Ordering::*};
use std::thread::JoinHandle;

/// кэш-линия(64) x2 = 128
#[repr(align(128))]
#[derive(Default)]
pub struct Pad<T>(pub T);

fn futex_wait(a: &AtomicU32, v: u32) {
    unsafe {
        libc::syscall(
            libc::SYS_futex,
            a.as_ptr(),
            libc::FUTEX_WAIT | libc::FUTEX_PRIVATE_FLAG,
            v,
            0usize,
        )
    };
}
fn futex_wake(a: &AtomicU32) {
    unsafe {
        libc::syscall(
            libc::SYS_futex,
            a.as_ptr(),
            libc::FUTEX_WAKE | libc::FUTEX_PRIVATE_FLAG,
            i32::MAX,
        )
    };
}

#[inline(never)]
fn spin_while(a: &AtomicU32, v: u32, sleep: Option<&AtomicU32>) -> u32 {
    let mut i = 0u32;
    loop {
        let x = a.load(Acquire);
        if x != v {
            return x;
        }
        i += 1;
        if i < 2000 {
            std::hint::spin_loop();
        } else if let Some(sl) = sleep {
            sl.fetch_add(1, SeqCst);
            if a.load(SeqCst) == v {
                futex_wait(a, v);
            }
            sl.fetch_sub(1, SeqCst);
        } else {
            std::thread::yield_now();
        }
    }
}

pub fn wait_zero(a: &AtomicU32) {
    loop {
        let x = a.load(Acquire);
        if x == 0 {
            return;
        }
        spin_while(a, x, None);
    }
}

type Job = (*const (), unsafe fn(*const (), usize));
unsafe fn call<F: Fn(usize) + Sync>(p: *const (), t: usize) {
    unsafe { (*p.cast::<F>())(t) }
}

struct Shared {
    epoch: Pad<AtomicU32>,
    left: Pad<AtomicU32>,
    sleepers: Pad<AtomicU32>,
    stop: AtomicBool,
    job: UnsafeCell<Job>,
}
unsafe impl Sync for Shared {}
unsafe impl Send for Shared {}

pub struct Pool {
    sh: Arc<Shared>,
    hands: Vec<JoinHandle<()>>,
    pub threads: usize,
}

/// сперва ядра, потом гипертреды
fn pin(t: usize) {
    let cpus = std::thread::available_parallelism().map_or(1, |x| x.get());
    let cores = cpus.div_ceil(2);
    let cpu = if t < cores {
        2 * t
    } else {
        2 * (t - cores) + 1
    };
    unsafe {
        let mut s: libc::cpu_set_t = std::mem::zeroed();
        libc::CPU_SET(cpu, &mut s);
        libc::sched_setaffinity(0, size_of_val(&s), &s);
    }
}

impl Pool {
    /// главный поток тоже считает
    pub fn new(threads: usize) -> Self {
        let sh = Arc::new(Shared {
            epoch: Pad::default(),
            left: Pad::default(),
            sleepers: Pad::default(),
            stop: AtomicBool::new(false),
            job: UnsafeCell::new((std::ptr::null(), |_, _| ())),
        });
        let hands = (1..threads)
            .map(|t| {
                let sh = sh.clone();
                std::thread::spawn(move || {
                    pin(t);
                    let mut e = 0;
                    loop {
                        e = spin_while(&sh.epoch.0, e, Some(&sh.sleepers.0));
                        if sh.stop.load(Relaxed) {
                            return;
                        }
                        unsafe {
                            let (p, f) = *sh.job.get();
                            f(p, t);
                        }
                        sh.left.0.fetch_sub(1, Release);
                    }
                })
            })
            .collect();
        if threads > 1 {
            pin(0);
        }
        Pool { sh, hands, threads }
    }

    fn kick(&self) {
        self.sh.epoch.0.fetch_add(1, SeqCst);
        if self.sh.sleepers.0.load(SeqCst) > 0 {
            futex_wake(&self.sh.epoch.0);
        }
    }

    pub fn run<F: Fn(usize) + Sync>(&mut self, f: F) {
        if self.threads > 1 {
            unsafe { *self.sh.job.get() = ((&raw const f).cast(), call::<F>) };
            self.sh.left.0.store(self.threads as u32 - 1, Relaxed);
            self.kick();
        }
        f(0);
        wait_zero(&self.sh.left.0);
    }
}
impl Drop for Pool {
    fn drop(&mut self) {
        self.sh.stop.store(true, Relaxed);
        self.kick();
        for h in self.hands.drain(..) {
            let _ = h.join();
        }
    }
}
