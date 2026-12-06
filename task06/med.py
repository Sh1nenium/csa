"""Запустить программу R раз, медиана каждой строки ns/el. python3 med.py R ./ilp-small"""
import re, statistics, subprocess, sys

R, cmd = int(sys.argv[1]), sys.argv[2:]
vals, order = {}, []
for _ in range(R):
    out = subprocess.run(["taskset", "-c", "2", *cmd], capture_output=True, text=True, check=True).stdout
    for line in out.splitlines():
        m = re.match(r"(sum|poly)\s+(\S+)\s+([\d.]+) ns/el", line)
        if m:
            k = f"{m[1]} {m[2]}"
            if k not in vals: order.append(k)
            vals.setdefault(k, []).append(float(m[3]))
for k in order:
    v = sorted(vals[k])
    print(f"{k:14s} med {statistics.median(v):7.3f}  min {v[0]:7.3f}  max {v[-1]:7.3f} ns/el")
