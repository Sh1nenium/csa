"""Медиана по нескольким запускам программы: python3 agg.py out.csv run1.csv run2.csv ..."""
import csv, statistics, sys

out, files = sys.argv[1], sys.argv[2:]
rows = {}
head = None
for f in files:
    r = list(csv.reader(open(f)))
    head = r[0]
    for row in r[1:]:
        key = tuple(v for h, v in zip(head, row) if not h.startswith(("ns", "miss")))
        rows.setdefault(key, []).append([float(v) for h, v in zip(head, row) if h.startswith(("ns", "miss"))])
keys_h = [h for h in head if not h.startswith(("ns", "miss"))]
met_h = [h for h in head if h.startswith(("ns", "miss"))]
with open(out, "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(keys_h + met_h)
    for k, vals in rows.items():
        w.writerow(list(k) + [f"{statistics.median(c):.4f}" for c in zip(*vals)])
