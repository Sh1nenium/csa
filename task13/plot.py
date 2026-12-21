import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

rows = [l.split() for l in open("data/search.csv")][1:]
plt.figure(figsize=(7, 4.5))
for v in dict.fromkeys(r[1] for r in rows):
    p = [r for r in rows if r[1] == v]
    plt.plot([int(r[0]) for r in p], [float(r[2]) for r in p], "o-", ms=3, label=v)
for name, b in (("L1", 48 * 2**10), ("L2", 1.25 * 2**20), ("L3", 12 * 2**20)):
    plt.axvline(b / 4, color="gray", ls="--", lw=0.8)
    plt.text(b / 4, 1200, name, ha="right", fontsize=8)
plt.xscale("log", base=2)
plt.yscale("log")
plt.xlabel("n, элементов int")
plt.ylabel("нс на запрос")
plt.title("lower_bound, 10⁶ случайных запросов")
plt.grid(True, which="both", alpha=0.3)
plt.legend(fontsize=8)
plt.tight_layout()
plt.savefig("search.png", dpi=150)

rows = [l.split() for l in open("data/sort.txt") if l[0].isdigit()]
plt.figure(figsize=(6, 4))
for v in dict.fromkeys(r[1] for r in rows):
    p = [r for r in rows if r[1] == v]
    plt.plot([int(r[0]) for r in p], [float(r[2]) for r in p], "o-", ms=3, label=v)
plt.xscale("log")
plt.yscale("log")
plt.xlabel("n")
plt.ylabel("нс на элемент")
plt.title("сортировка случайных uint32")
plt.grid(True, which="both", alpha=0.3)
plt.legend(fontsize=8)
plt.tight_layout()
plt.savefig("sort.png", dpi=150)
