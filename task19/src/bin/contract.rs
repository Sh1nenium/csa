//! проверка run.sh
use sgemm::util::*;
use std::{fs, process::Command, time::Instant};

fn main() {
    let d = std::env::temp_dir().join(format!("sgemm-{}", std::process::id()));
    fs::create_dir(&d).unwrap();
    let p = |s: &str| d.join(s);
    let raw = |v: &[f32]| v.iter().flat_map(|x| x.to_le_bytes()).collect::<Vec<u8>>();
    let mut ok = true;
    println!(
        "{:>5} {:>10} {:>12} {:>12}",
        "n", "ошибка", "весь run.sh", "GFLOPS с файлами"
    );
    for n in [1usize, 7, 64, 257, 1000, 1023, 1025, 1920] {
        let (a, b) = (raw(&random(n * n, 3)), raw(&random(n * n, 4)));
        fs::write(p("a"), &a).unwrap();
        fs::write(p("b"), &b).unwrap();
        fs::write(p("c"), vec![0xffu8; n * n * 4 + 1000]).unwrap(); // старый C длиннее
        let mut ms = vec![];
        for _ in 0..15 {
            let t = Instant::now();
            let s = Command::new("./run.sh")
                .arg(n.to_string())
                .args([p("a"), p("b"), p("c")])
                .status()
                .unwrap();
            ms.push(t.elapsed().as_secs_f64() * 1e3);
            ok &= s.success();
        }
        ms.sort_by(f64::total_cmp);
        let c = fs::read(p("c")).unwrap();
        ok &= c.len() == n * n * 4
            && fs::read(p("a")).unwrap() == a
            && fs::read(p("b")).unwrap() == b;
        let c: Vec<f32> = c
            .as_chunks::<4>()
            .0
            .iter()
            .map(|&x| f32::from_le_bytes(x))
            .collect();
        let e = rel_err(&c, &reference(n, &random(n * n, 3), &random(n * n, 4)));
        ok &= e <= 1e-4;
        println!(
            "{n:>5} {e:>10.1e} {:>9.2} мс {:>12.1}",
            ms[7],
            2.0 * (n as f64).powi(3) / ms[7] / 1e6
        );
    }
    let bad = |x: &[&str]| {
        !Command::new("./run.sh")
            .args(x)
            .stderr(std::process::Stdio::null())
            .status()
            .unwrap()
            .success()
    };
    ok &= bad(&[]) && bad(&["0", "a", "b", "c"]) && bad(&["5", "/nope", "/nope", "/tmp/nope"]);
    fs::remove_dir_all(&d).unwrap();
    println!(
        "{}",
        if ok {
            "контракт выполнен"
        } else {
            "КОНТРАКТ НАРУШЕН"
        }
    );
    std::process::exit(!ok as i32);
}
