"""Citește jurnalul jocului automat: trebuie să țină aproape tot timpul cerut și memoria să nu crească după primele minute; niciun desen nu are voie să fie sărit."""
import re, sys
R = [tuple(map(float, re.findall(r'[\d.]+', l)[:3])) for l in open(sys.argv[1]) if l.strip()]; need = float(sys.argv[2]) if len(sys.argv) > 2 else 1700
warm = [m for t, m, _ in R if 240 <= t <= 480] or [R[0][1]]; end = [m for t, m, _ in R[-10:]]; a, b = sum(warm) / len(warm), sum(end) / len(end)
print(f'{R[-1][0]:.0f} s jucate, memorie {a:.0f} -> {b:.0f} MB, maxim {max(r[1] for r in R):.0f} MB'); ok = R[-1][0] >= need and b < a * 1.15 + 8 and max(r[1] for r in R) < 200
sar = [int(x) for x in re.findall(r'sărite (\d+)', open(sys.argv[1], encoding='utf-8').read())]
if sar and max(sar) > 0: print(f'{max(sar)} desene sărite: o rezervă de noduri din Pictor.swift este prea mică'); ok = False
print('TRECUT' if ok else 'PICAT'); sys.exit(0 if ok else 1)
