import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def load(f):
    rows = [l.split() for l in open(f)]
    return rows[0], [[float(x) for x in r] for r in rows[1:]]

KB, MB = 2**10, 2**20
caches = [("L1d 48K", 48 * KB), ("L2 1.25M", 1.25 * MB), ("L3 12M", 12 * MB)]

def marks():
    for name, b in caches:
        plt.axvline(b, color="gray", ls="--", lw=0.8)
        plt.text(b, plt.ylim()[1], name, rotation=90, va="top", ha="right", fontsize=8)

h, r = load("data/memlat.csv")
plt.figure(figsize=(7, 4.2))
plt.plot([x[1] for x in r], [x[3] for x in r], "o-", ms=3)
plt.xscale("log", base=2); plt.yscale("log")
plt.xlabel("размер массива, байт"); plt.ylabel("такты на обращение (log)")
plt.title("pointer chasing, i5-11400H"); plt.grid(True, which="both", alpha=0.3)
marks(); plt.tight_layout(); plt.savefig("memory-latency.png", dpi=150)

h, r = load("data/bw.csv")
plt.figure(figsize=(7, 4.2))
for k, name in enumerate(h[2:], start=2):
    plt.plot([x[1] for x in r], [x[k] for x in r], "o-", ms=3, label=name)
plt.xscale("log", base=2); plt.yscale("log")
plt.xlabel("размер массива, байт"); plt.ylabel("ГБ/с (log)")
plt.title("1 ядро, -O3 -march=native"); plt.grid(True, which="both", alpha=0.3); plt.legend()
marks(); plt.tight_layout(); plt.savefig("bandwidth.png", dpi=150)
