# сеть Бэтчера (odd-even merge) на 16 входов -> net16.h
def merge(lo, n, r):
    s = r * 2
    if s < n:
        yield from merge(lo, n, s)
        yield from merge(lo + r, n, s)
        yield from ((i, i + r) for i in range(lo + r, lo + n - r, s))
    else:
        yield (lo, lo + r)

def sort(lo, n):
    if n > 1:
        m = n // 2
        yield from sort(lo, m)
        yield from sort(lo + m, m)
        yield from merge(lo, n, 1)

net = list(sort(0, 16))
print(f"/* gen_net.py: сеть Бэтчера, {len(net)} компараторов */")
for i in range(0, len(net), 8):
    print(" ".join(f"CAS({a},{b})" for a, b in net[i:i + 8]))
