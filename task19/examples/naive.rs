//! cargo run --release --example naive 1920
fn main() {
    let n: usize = std::env::args()
        .nth(1)
        .and_then(|x| x.parse().ok())
        .unwrap_or(1920);
    let (a, b, mut c) = (
        sgemm::util::random(n * n, 1),
        sgemm::util::random(n * n, 2),
        vec![0f32; n * n],
    );
    let t = std::time::Instant::now();
    sgemm::naive::v0_ijk(n, &a, &b, &mut c);
    let s = t.elapsed().as_secs_f64();
    println!(
        "n={n}: {s:.2} с, {:.2} GFLOPS ({})",
        2.0 * (n as f64).powi(3) / s / 1e9,
        c[n]
    );
}
