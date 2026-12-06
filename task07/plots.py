"""data/*.csv -> branch-time.png, small-branches.png, binary-search.png. uv run plots.py"""
import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def rows(p): return list(csv.DictReader(open(p)))

# A
a = rows("data/a.csv")
fig, axs = plt.subplots(1, 2, figsize=(11, 4.2), sharey=True)
for ax, order in zip(axs, ["random", "sorted"]):
    for v in ["if_jcc", "if_O2", "tern", "mul", "all"]:
        pts = sorted((int(r["P"]), float(r["ns_per_el"])) for r in a
                     if r["order"] == order and r["version"] == v and r["n"] == "1000000")
        ax.plot(*zip(*pts), marker="o", ms=3, label=v)
    if order == "random":
        pts = sorted((int(r["P"]), float(r["ns_per_el"])) for r in a if r["n"] == "1000")
        ax.plot(*zip(*pts), "k--", label="if_jcc, n=1000")
    ax.set_title(f"{order}, n = 10⁶")
    ax.set_xlabel("порог P, %")
    ax.grid(alpha=0.3)
axs[0].set_ylabel("нс на элемент")
axs[0].legend()
plt.tight_layout(); plt.savefig("branch-time.png", dpi=150)

# B
b = rows("data/b.csv")
fig, axs = plt.subplots(1, 3, figsize=(12, 4), sharey=True)
data = ["random", "same", "alternate"]; vers = ["if", "tern", "mask"]
for ax, fn in zip(axs, ["absdiff", "relu", "max"]):
    for j, v in enumerate(vers):
        ys = [float(next(r["ns_per_call"] for r in b if r["func"] == fn and r["data"] == d and r["version"] == v)) for d in data]
        ax.bar([i + (j - 1) * 0.27 for i in range(3)], ys, 0.27, label=v)
    ax.set_xticks(range(3), data); ax.set_title(fn); ax.grid(axis="y", alpha=0.3)
axs[0].set_ylabel("нс на вызов"); axs[0].legend()
plt.tight_layout(); plt.savefig("small-branches.png", dpi=150)

# D
d = rows("data/d.csv")
fig, axs = plt.subplots(1, 2, figsize=(11, 4.2))
for v in ["branchy", "tern", "cmov", "prefetch"]:
    pts = sorted((int(r["log2n"]), float(r["ns_per_query"]), float(r["miss_per_query"])) for r in d if r["version"] == v)
    xs = [2 ** p[0] for p in pts]
    axs[0].plot(xs, [p[1] for p in pts], marker="o", label=v)
    axs[1].plot(xs, [p[2] for p in pts], marker="o", label=v)
for ax, yl in zip(axs, ["нс на запрос", "branch-misses на запрос"]):
    ax.set_xscale("log", base=2); ax.set_xlabel("размер массива, элементов"); ax.set_ylabel(yl); ax.grid(alpha=0.3)
axs[0].set_yscale("log"); axs[0].legend()
plt.tight_layout(); plt.savefig("binary-search.png", dpi=150)
