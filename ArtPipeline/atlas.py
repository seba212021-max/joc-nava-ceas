"""Strânge cadrele în pagini de cel mult 2048 × 2048, grupate după ordinea de desenare, și scrie tabelul lor."""
import glob, json, os, sys
import numpy as np
from PIL import Image

src, out = sys.argv[1:3]; os.makedirs(out, exist_ok=True); PAG = {"nava": [], "inamici": [], "fx": []}
for g, d in (("nava", "nava"), ("inamici", "ina"), ("fx", "fx")):
    for f in sorted(glob.glob(f"{src}/{d}/*.npz")):
        z = np.load(f); c = z["c"]; a = c[..., 3] > 2; n = os.path.basename(f)[:-4]
        if not a.any(): c = c[:1, :1]; b = (0, 0, 1, 1)
        else: ys, xs = np.where(a.any(1))[0], np.where(a.any(0))[0]; b = (xs[0], ys[0], xs[-1] + 1, ys[-1] + 1)
        h, w = z["c"].shape[:2]; PAG[g].append((n, z["c"][b[1]:b[3], b[0]:b[2]], z["m"][b[1]:b[3], b[0]:b[2]] if "m" in z else None, w / 2 - b[0], h / 2 - b[1]))
T = {}; pages = []
for g, L in PAG.items():
    L.sort(key=lambda q: (-q[1].shape[0], q[0])); S = 2048; shelves = []; y = 0; pos = {}
    for n, c, m, ax, ay in L:
        h, w = c.shape[0] + 2, c.shape[1] + 2
        for s in shelves:
            if s[1] >= h and s[2] + w <= S and h > s[1] * .6: pos[n] = (s[2], s[0]); s[2] += w; break
        else: shelves.append([y, h, w]); pos[n] = (0, y); y += h
    if y > S: sys.exit(f"Pagina {g} are nevoie de {y} px")
    H = y + y % 2; P = np.zeros((H, S, 4), np.uint8); M = np.zeros((H, S, 3), np.uint8); M[:] = (128, 128, 0); has = False
    for n, c, m, ax, ay in L:
        x, yy = pos[n]; h, w = c.shape[:2]; P[yy:yy + h, x:x + w] = c; T[n] = [len(pages), x, yy, w, h, round(float(ax), 2), round(float(ay), 2)]
        if m is not None: M[yy:yy + h, x:x + w] = m; has = True
    Image.fromarray(P).save(f"{out}/{g}.png", optimize=False, compress_level=9); pages.append([g, S, H])
    if has: Image.fromarray(M).save(f"{out}/{g}_h.png", compress_level=9)
    print(g, len(L), "cadre", H, "px")
# fiecare țeavă se retrage singură: cadrul tunurilor se taie pe axa navei
for n in [k for k in T if k.startswith("tun_")]: g, x, y, w, h, ax, ay = T.pop(n); m = int(round(ax)); T["tunst" + n[3:]] = [g, x, y, m, h, ax, ay]; T["tundr" + n[3:]] = [g, x + m, y, w - m, h, round(ax - m, 2), ay]
anc = {}
for f in glob.glob(f"{src}/nava/ancore_*.json"): anc.update(json.load(open(f)))
json.dump({"pagini": pages, "cadre": T, "ancore": anc}, open(f"{out}/atlas.json", "w"), separators=(",", ":"), sort_keys=True)
for f in glob.glob(f"{src}/bg/*.png"): im = Image.open(f).convert("RGB"); im.save(f"{out}/{os.path.basename(f)}", compress_level=9)
