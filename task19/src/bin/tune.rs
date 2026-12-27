//! tune n сек поток,kc,mc,strassen ...
//! фл/такт, потолок 32
use sgemm::{
    avx512::{Cfg, Gemm},
    huge::zeros,
    util::{cycles_open, cycles_read, random},
};
use std::time::Instant;

fn main() {
    let v: Vec<String> = std::env::args().skip(1).collect();
    let (n, sec): (usize, f64) = (v[0].parse().unwrap(), v[1].parse().unwrap());
    let fd = cycles_open();
    let mut g: Vec<_> = v[2..]
        .iter()
        .map(|s| {
            let p: Vec<usize> = s.split(',').map(|x| x.parse().unwrap()).collect();
            let on = |l| if p[3] >= l { 0 } else { usize::MAX };
            let cfg = Cfg {
                kc: p[1],
                mc: p[2],
                strassen: [on(1), on(2)],
                par: 0,
            };
            (s, p[0], Gemm::new(p[0], cfg), vec![], vec![])
        })
        .collect();
    let (a, b, mut c) = (random(n * n, 1), random(n * n, 2), zeros(n * n));
    let flop = 2.0 * (n as f64).powi(3);
    let t0 = Instant::now();
    while g[0].3.len() < 5 || t0.elapsed().as_secs_f64() < sec {
        for (_, t, g, ts, cs) in &mut g {
            g.mul(n, &a, &b, &mut c); // прогрев
            let (t1, c1) = (Instant::now(), cycles_read(fd));
            g.mul(n, &a, &b, &mut c);
            ts.push(flop / t1.elapsed().as_secs_f64() / 1e9);
            cs.push(flop / (cycles_read(fd) - c1) as f64);
            let _ = t;
        }
    }
    println!(
        "n={n}\n{:<22} {:>8} {:>8} {:>9} {:>8}",
        "потоки,kc,mc,штр", "медиана", "лучшее", "фл/такт", "лучшее"
    );
    for (s, _, _, mut ts, mut cs) in g {
        ts.sort_by(f64::total_cmp);
        cs.sort_by(f64::total_cmp);
        println!(
            "{s:<22} {:>8.1} {:>8.1} {:>9.2} {:>8.2}",
            ts[ts.len() / 2],
            ts[ts.len() - 1],
            cs[cs.len() / 2],
            cs[cs.len() - 1]
        );
    }
}
