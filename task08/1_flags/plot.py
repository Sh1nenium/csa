import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
r = list(csv.DictReader(open("1_flags/flags.csv")))
plt.figure(figsize=(6, 3.8))
plt.bar([x["build"] for x in r], [float(x["ns_per_el"]) for x in r])
for i, x in enumerate(r):
    plt.text(i, float(x["ns_per_el"]), x["ns_per_el"], ha="center", va="bottom")
plt.ylabel("нс на элемент (медиана 5)")
plt.xlabel("флаги gcc")
plt.title("add_arrays, N = 10⁶ int32")
plt.tight_layout()
plt.savefig("1_flags/flags.png", dpi=150)
