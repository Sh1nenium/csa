"""10 раундов, в каждом все версии в случайном порядке (чередование A/B), пауза между запусками.
python3 bench.py [раундов] -> data/times.csv"""
import csv, os, random, subprocess, sys, time

VERSIONS = ["v0_orig", "v1_fix", "v2_rows", "v3_lut", "v4_stats", "v5_swap", "v6_u8", "h_ftz"]
ROUNDS = int(sys.argv[1]) if len(sys.argv) > 1 else 10
CMD = ["taskset", "-c", "2", None, "--n", "2048", "--steps", "200", "--out", "/dev/null"]

os.makedirs("data", exist_ok=True)
random.seed(1)
with open("data/times.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["round", "order", "version", "seconds"])
    for r in range(1, ROUNDS + 1):
        order = VERSIONS[:]
        random.shuffle(order)
        for pos, v in enumerate(order):
            CMD[3] = f"build/{v}"
            t0 = time.perf_counter()
            subprocess.run(CMD, check=True)
            t = time.perf_counter() - t0
            w.writerow([r, pos, v, f"{t:.4f}"])
            f.flush()
            print(f"round {r} {v:9s} {t:7.3f} s", flush=True)
            time.sleep(2)
