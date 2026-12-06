"""data/times.csv -> таблица (медиана, min, max, IQR, CV) + data/times.png. uv run analyze.py"""
import csv, statistics

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

t = {}
for r in csv.DictReader(open("data/times.csv")):
    t.setdefault(r["version"], []).append(float(r["seconds"]))
order = [v for v in ["v0_orig", "v1_fix", "v2_rows", "v3_lut", "v4_stats", "v5_swap", "v6_u8", "h_ftz"] if v in t]

base = statistics.median(t["v1_fix"])
print("| версия | n | медиана, с | min | max | IQR | CV | к baseline |")
print("|---|---|---|---|---|---|---|---|")
prev = None
for v in order:
    x = sorted(t[v])
    q1, _, q3 = statistics.quantiles(x, n=4)
    med = statistics.median(x)
    cv = statistics.stdev(x) / statistics.mean(x) * 100
    print(f"| {v} | {len(x)} | {med:.3f} | {x[0]:.3f} | {x[-1]:.3f} | {q3 - q1:.3f} | {cv:.1f}% | {base / med:.2f}x |")

fig, ax = plt.subplots(figsize=(9, 4.5))
ax.boxplot([t[v] for v in order], tick_labels=order, showfliers=False)
for i, v in enumerate(order, 1):
    ax.scatter([i] * len(t[v]), t[v], s=12, alpha=0.6)
ax.set_yscale("log")
ax.set_ylabel("время, с (log)")
ax.set_title("heat --n 2048 --steps 200, 10 запусков, taskset -c 2")
ax.grid(True, which="both", axis="y", alpha=0.3)
plt.xticks(rotation=20)
plt.tight_layout()
plt.savefig("data/times.png", dpi=150)
