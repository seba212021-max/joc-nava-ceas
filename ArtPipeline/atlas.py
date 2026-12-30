"""Strânge cadrele în pagini de cel mult 2048 × 2048, grupate după ordinea de desenare, și scrie tabelul lor."""
import glob, json, os, sys
import numpy as np
from PIL import Image

# atlas.py <sursa> <iesire>            paginile comune: inamici și efecte
# atlas.py <sursa> <iesire> sef_<familie>  pagina unei familii de boși; se încarcă doar înaintea luptei cu ea
# atlas.py <sursa> <iesire> <nava> V T  pagina unei nave, cu V viraje și T trepte de deschidere; se încarcă doar nava folosită
src, out = sys.argv[1:3]; os.makedirs(out, exist_ok=True); NAVA = sys.argv[3] if len(sys.argv) > 3 else None; SEF = bool(NAVA) and NAVA.startswith("sef_"); PAG = {"nava": []} if NAVA else {"inamici": [], "fx": []}
for g in PAG:
    for f in sorted(glob.glob(f"{src}/{'ina' if g == 'inamici' else g}/*.npz")) if not NAVA else sorted(glob.glob(f"{src}/*.npz")):
        z = np.load(f); c = z["c"]; a = c[..., 3] > 2; n = os.path.basename(f)[:-4]
        if n.startswith("ranit") and not n.endswith("_0"): continue   # carena avariată se arată doar cu aripile închise
        if not a.any(): b = (0, 0, 1, 1)
        else: ys, xs = np.where(a.any(1))[0], np.where(a.any(0))[0]; b = (xs[0], ys[0], xs[-1] + 1, ys[-1] + 1)
        h, w = z["c"].shape[:2]; PAG[g].append((n, z["c"][b[1]:b[3], b[0]:b[2]], z["m"][b[1]:b[3], b[0]:b[2]] if "m" in z else None, w / 2 - b[0] - (z["o"][0] if "o" in z else 0), h / 2 - b[1] + (z["o"][1] if "o" in z else 0)))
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
    F = NAVA if SEF else f"nava_{NAVA}" if NAVA else g
    Image.fromarray(P).save(f"{out}/{F}.png", optimize=False, compress_level=9); pages.append([g, S, H])
    if has: Image.fromarray(M).save(f"{out}/{F}_h.png", compress_level=9)
    print(g, len(L), "cadre", H, "px")
# fiecare țeavă se retrage singură: cadrul tunurilor se taie pe axa navei
for n in [k for k in T if k.startswith("tun_")]: g, x, y, w, h, ax, ay = T.pop(n); m = int(round(ax)); T["tunst" + n[3:]] = [g, x, y, m, h, ax, ay]; T["tundr" + n[3:]] = [g, x + m, y, w - m, h, round(ax - m, 2), ay]
J = {"pagini": pages, "cadre": T}
if NAVA and not SEF:
    anc = {}
    for f in glob.glob(f"{src}/ancore_*.json"): anc.update(json.load(open(f)))
    J |= {"ancore": anc, "viraje": int(sys.argv[4]), "trepte": int(sys.argv[5])}
json.dump(J, open(f"{out}/{NAVA if SEF else 'nava_' + NAVA if NAVA else 'atlas'}.json", "w"), separators=(",", ":"), sort_keys=True)
if not NAVA:
    for f in glob.glob(f"{src}/bg/*.png"): im = Image.open(f).convert("RGB"); im.save(f"{out}/{os.path.basename(f)}", compress_level=9)
