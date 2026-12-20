import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

rows = [l.split() for l in open("data/transpose.csv")][1:]
plt.figure(figsize=(7, 4.2))
for n, color in (("4096", "C0"), ("4112", "C1")):
    b = [r for r in rows if r[0] == n and r[1] == "block"]
    plt.plot([int(r[2]) for r in b], [float(r[3]) for r in b], "o-", color=color, label=f"block, n={n}")
    for v, ls in (("naive", "--"), ("rec", ":")):
        y = next(float(r[3]) for r in rows if r[0] == n and r[1] == v)
        plt.axhline(y, color=color, ls=ls, lw=1, label=f"{v}, n={n}")
plt.xscale("log", base=2)
plt.ylim(bottom=0)
plt.xlabel("размер блока b")
plt.ylabel("мс")
plt.title("транспонирование float n×n")
plt.grid(True, alpha=0.3)
plt.legend(fontsize=8)
plt.tight_layout()
plt.savefig("transpose.png", dpi=150)
