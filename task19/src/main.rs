//! sgemm N A.bin B.bin C.bin
//! SGEMM_THREADS, SGEMM_TIME=1
use sgemm::huge::zeros;
use std::{fs, io, io::Write, os::fd::AsRawFd, time::Instant};

/// mmap вместо чтения
fn map(path: &str, n: usize) -> io::Result<&'static [f32]> {
    let f = fs::File::open(path)?;
    let len = n * n * 4;
    if f.metadata()?.len() != len as u64 {
        return Err(io::Error::other(format!("{path}: нужно ровно {len} байт")));
    }
    unsafe {
        let p = libc::mmap(
            std::ptr::null_mut(),
            len,
            libc::PROT_READ,
            libc::MAP_PRIVATE | libc::MAP_POPULATE,
            f.as_raw_fd(),
            0,
        );
        if p == libc::MAP_FAILED {
            return Err(io::Error::last_os_error());
        }
        Ok(std::slice::from_raw_parts(p.cast(), n * n))
    }
}

fn mul(n: usize, a: &[f32], b: &[f32], c: &mut [f32]) {
    #[cfg(target_feature = "avx512f")]
    {
        // 1 поток на ядро
        let cores = std::thread::available_parallelism().map_or(1, |x| x.get().div_ceil(2));
        let t = std::env::var("SGEMM_THREADS")
            .ok()
            .and_then(|x| x.parse().ok())
            .unwrap_or(cores)
            .max(1);
        let cfg = sgemm::avx512::Cfg::auto(t);
        let mut g = sgemm::avx512::Gemm::new(if n < cfg.par { 1 } else { t }, cfg);
        g.mul(n, a, b, c);
        std::mem::forget(g);
    }
    #[cfg(not(target_feature = "avx512f"))]
    sgemm::avx2::v3_avx2(n, a, b, c);
}

fn run(n: usize, v: &[String]) -> io::Result<()> {
    let t0 = Instant::now();
    let (a, b) = (map(&v[1], n)?, map(&v[2], n)?);
    let t1 = Instant::now();
    let mut c = zeros(n * n);
    mul(n, a, b, &mut c);
    let t2 = Instant::now();
    let mut f = fs::OpenOptions::new()
        .write(true)
        .create(true)
        .truncate(false)
        .open(&v[3])?;
    f.write_all(unsafe { std::slice::from_raw_parts(c.as_ptr().cast(), n * n * 4) })?;
    f.set_len((n * n * 4) as u64)?;
    if std::env::var_os("SGEMM_TIME").is_some() {
        let ms = |a: Instant, b: Instant| (b - a).as_secs_f64() * 1e3;
        eprintln!(
            "чтение {:.2} мс, умножение {:.2} мс, запись {:.2} мс",
            ms(t0, t1),
            ms(t1, t2),
            ms(t2, Instant::now())
        );
    }
    std::mem::forget(c);
    Ok(())
}

fn main() {
    let v: Vec<String> = std::env::args().skip(1).collect();
    let n = v
        .first()
        .and_then(|x| x.parse::<usize>().ok())
        .filter(|&n| n > 0 && n < 1 << 20);
    let (Some(n), 4) = (n, v.len()) else {
        eprintln!("sgemm N A.bin B.bin C.bin");
        std::process::exit(2);
    };
    if let Err(e) = run(n, &v) {
        eprintln!("ошибка: {e}");
        std::process::exit(1);
    }
    std::process::exit(0);
}
