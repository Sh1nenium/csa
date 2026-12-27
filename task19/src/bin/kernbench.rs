fn main() {
    let fd = sgemm::util::cycles_open();
    println!("  kc  A в L1  A в L2  A в L3   (флоп/такт, потолок 32)");
    for kc in [64, 128, 192, 256, 320, 384, 512, 768, 1024] {
        let l1 = sgemm::avx512::kern_bench(kc, 1, fd);
        println!(
            "{kc:>4} {l1:>7.1} {:>7.1} {:>7.1}",
            sgemm::avx512::kern_bench(kc, 24 * 384 / kc, fd),
            sgemm::avx512::kern_bench(kc, 200 * 384 / kc, fd)
        );
    }
}
