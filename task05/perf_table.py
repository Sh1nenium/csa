"""data/perf-*.csv -> таблица счётчиков по версиям. python3 perf_table.py"""
import csv

V = ["v0_orig", "v1_fix", "v2_rows", "v3_lut", "v4_stats", "v5_swap", "v6_u8", "h_ftz"]
print("| версия | instr, 10⁹ | cycles, 10⁹ | IPC | branch-miss, 10⁶ | % br | cache-miss, 10⁶ | cache-ref, 10⁶ |")
print("|---|---|---|---|---|---|---|---|")
for v in V:
    c = {}
    for row in csv.reader(open(f"data/perf-{v}.csv")):
        if len(row) > 2 and row[0] and row[0][0].isdigit():
            c[row[2].split(":")[0]] = float(row[0])
    print(f"| {v} | {c['instructions']/1e9:.1f} | {c['cycles']/1e9:.1f} | {c['instructions']/c['cycles']:.2f} | "
          f"{c['branch-misses']/1e6:.0f} | {c['branch-misses']/c['branches']*100:.1f} | "
          f"{c['cache-misses']/1e6:.0f} | {c['cache-references']/1e6:.0f} |")
