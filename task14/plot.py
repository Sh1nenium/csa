import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

r = list(csv.DictReader(open("data/ext.csv"), delimiter=" "))[:4]
x = [f"k={q['k']}\nпроходов {q['passes']}" for q in r]
a = [float(q["split_s"]) for q in r]
b = [float(q["merge_s"]) for q in r]
plt.figure(figsize=(6, 4))
plt.bar(x, a, label="куски: чтение, сортировка, запись")
plt.bar(x, b, bottom=a, label="слияние")
plt.ylabel("с")
plt.title("внешняя сортировка 2 ГБ, RAM 512 МБ")
plt.legend()
plt.tight_layout()
plt.savefig("merge.png", dpi=150)
