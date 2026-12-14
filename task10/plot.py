import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def load(f):
    rows = [l.split() for l in open(f)][1:]
    return [[float(x) for x in r] for r in rows]

r = load("data/stride.csv")
plt.figure(figsize=(6, 4))
plt.plot([x[0] for x in r], [x[1] for x in r], "o-")
plt.xscale("log", base=2); plt.xlabel("шаг, байт"); plt.ylabel("нс на обращение")
plt.title("stride, 256 МБ"); plt.grid(True, alpha=0.3)
plt.axvline(64, color="gray", ls="--", lw=0.8); plt.tight_layout(); plt.savefig("stride.png", dpi=150)

r = load("data/assoc.csv")
plt.figure(figsize=(7, 4))
for S in (4096, 4160):
    q = [x for x in r if x[0] == S]
    plt.plot([x[1] for x in q], [x[2] for x in q], "o-", ms=3, label=f"шаг {S}")
for k, t in ((12, "12 путей L1"), (64, "64 записи DTLB"), (320, "16 наборов × 20 путей L2")):
    plt.axvline(k, color="gray", ls="--", lw=0.8)
    plt.text(k, 50, t, rotation=90, va="top", ha="right", fontsize=8)
plt.xscale("log", base=2); plt.xlabel("k адресов"); plt.ylabel("такты на обращение")
plt.title("ассоциативность"); plt.grid(True, alpha=0.3); plt.legend(); plt.tight_layout()
plt.savefig("assoc.png", dpi=150)

r = load("data/mlp.csv")
plt.figure(figsize=(6, 4))
for h, name in ((0, "4 КБ страницы"), (1, "2 МБ (MADV_HUGEPAGE)")):
    q = [x for x in r if x[0] == h]
    plt.plot([x[1] for x in q], [1e3 / x[2] for x in q], "o-", label=name)
plt.xscale("log", base=2); plt.xlabel("m цепочек"); plt.ylabel("млн обращений / с")
plt.title("MLP, pointer chasing 1 ГБ"); plt.grid(True, alpha=0.3); plt.legend(); plt.tight_layout()
plt.savefig("mlp.png", dpi=150)
