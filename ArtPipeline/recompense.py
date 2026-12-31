"""Obiectele din răsplățile Endless care apar în luptă: cristalul în care îngheață inamicii, cioburile lui și Pip, drona de companie.
python3 recompense.py <iesire ina>   |   cu EFECTE=<iesire fx>: lama Coasei, soarele negru și cununa lui (fără Blender)"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

if os.environ.get("EFECTE"):
    from arme import *
    out = os.environ["EFECTE"]
    # Coasa: semilună subțire de energie, cu vârfuri lungi și tăișul aprins
    n = 92; x, y = radial(n); k = 10; im = Image.new("L", (n * k, n * k)); d = ImageDraw.Draw(im); d.ellipse([5 * k, 5 * k, 87 * k, 87 * k], fill=255); d.ellipse([1 * k, 24 * k, 91 * k, 124 * k], fill=0); m = np.asarray(im.resize((n, n), Image.LANCZOS)) / 255.0
    r = np.hypot(x, y); ta = m * np.exp(-((r - .86) / .05) ** 2); jos_ = gaussian_filter(m, 1.6); gy, gx = np.gradient(jos_); lam = np.clip(.5 + 3 * (gx * .5 + gy * .8), .15, 1.3); h1 = gaussian_filter(ta, 1.6); h2 = gaussian_filter(ta, 4.5)
    rgb = col(m * lam * .55, "#7f6bff") + col(ta, "#ffffff") * 1.25 + col(h1, "#9ff4ff") * 1.5 + col(h2, "#4a7bff") * 1.7; save(out, "coasa", rgb, np.clip(m * .9 + h1 * .8 + h2 * .9, 0, 1))
    # soarele negru: discul (fx, acoperă) și cununa (lumină, se adună); cununa se rotește în două straturi
    n = 132; x, y = radial(n); r = np.hypot(x, y); disc = 1 - step(.90, .985, r); mar = np.exp(-((r - .90) / .05) ** 2) * disc; sf = np.sqrt(np.clip(1 - (r / .95) ** 2, 0, 1)); rgb = col(disc * (.012 + .02 * (1 - sf)), "#7a5cff") + col(mar * np.clip(.5 - .6 * x + .5 * y, 0, 1) * .5, "#b9a0ff"); save(out, "soare_negru", rgb, disc)
    n = 248; x, y = radial(n); r = np.hypot(x, y); a = np.arctan2(y, x); R0 = 66 / 124; q = fbm((16, 384), (2, 24), 71, 4); w = map_coordinates(q, [np.full(r.shape, 3.0), (a / (2 * np.pi) % 1) * 384], order=1, mode="grid-wrap"); w2 = map_coordinates(q, [np.full(r.shape, 9.0), (a / (2 * np.pi) % 1) * 384], order=1, mode="grid-wrap")
    raze = np.clip(.55 + .8 * w, .08, 1.6); L = .10 + .20 * raze + .10 * np.clip(np.cos(2 * a), 0, 1); e = np.clip(r - R0, 0, 1); fir = np.exp(-e / (L * .42)) * (r > R0 - .02) * (.65 + .55 * np.clip(w2 * 1.6, -.6, 1)); inel = np.exp(-((r - R0) / .018) ** 2); marg = (1 - step(.60, .99, r)) ** 1.3
    rgb = (col(inel * 1.2, "#ffffff") + col(np.clip(fir, 0, 1.3), "#ffd9a0") * .9 + col(np.exp(-e / (L * .9)) * (r > R0 - .02) * .5, "#8a5cff")) * marg[..., None]; save(out, "cununa", rgb)
    sys.exit()

from kit import *
out = sys.argv[1]; os.makedirs(out, exist_ok=True); reset(); studio(.62); root = empty("root")
def randeaza(nume, w, h): camera(w, h); bpy.context.view_layer.update(); c, m = bake(shot()); np.savez_compressed(f"{out}/{nume}.npz", c=c, m=m)
def ascunde():
    for x in list(bpy.data.objects):
        if x.type == "MESH": bpy.data.objects.remove(x)
M = [plain(f"c{k}", c, .35, .05, 1) for k, c in enumerate(("#4a9cff", "#9fdcff", "#2f6ae0", "#e4f7ff"))]; M.append(glow("fata", "#8fe0ff", .9))
def prisma(r, L, at, rot, par, seed, n=6):
    """Ac de cristal: prismă cu două vârfuri."""
    z = np.random.default_rng(seed); A = [2 * math.pi * k / n + .2 * (z.random() - .5) for k in range(n)]; I = lambda k, h: [(r * k * math.cos(a), r * k * math.sin(a), h) for a in A]; vs = I(.8, -.12 * L) + I(1, .55 * L) + [(r * .2, 0, L), (0, 0, -.35 * L)]
    fs = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [(n + i, n + (i + 1) % n, 2 * n) for i in range(n)] + [((i + 1) % n, i, 2 * n + 1) for i in range(n)]; o = add("c", vs, fs, M[0], par, smooth=False)
    for m in M[1:]: o.data.materials.append(m)
    for f in o.data.polygons: f.material_index = int(z.integers(len(M)))
    o.location = at; o.rotation_euler = rot; return o
if not os.environ.get("NUMAI") or os.environ["NUMAI"] == "cristale":
    for v in range(2):
        z = np.random.default_rng(3 + v)
        for k in range(15): a = k * 2.4 + v; t = .25 + .75 * (k / 14); u = Vector((math.cos(a) * t, math.sin(a) * t, 1.15 - t)); prisma(.13 + .10 * (1 - t) + .03 * z.random(), .62 + .30 * z.random(), tuple(u * .08), tuple(u.to_track_quat("Z", "Y").to_euler()), root, 20 * v + k)
        randeaza(f"inghetat.{v}", 64, 64); ascunde()
    for k in range(6): prisma(.10 + .02 * (k % 3), .34 + .05 * (k % 2), (0, -.08, 0), (math.radians(90 + 14 * k), math.radians(25 * k), math.radians(20)), root, 60 + k, 4 + k % 3); randeaza(f"aschie_c.{k}", 30, 30); ascunde()
if not os.environ.get("NUMAI") or os.environ["NUMAI"] == "pip":
    al = hull("alb", "#f2faf6", metal=.3, rough=.16, panel=.0, wear=.05, line=.0); ver = hull("verde", "#1fb578", metal=.45, rough=.18, panel=.0, wear=.05, line=.0); au = plain("aur", "#e8b957", 1, .2); inc = plain("inc", "#071712", .4, .10, 1); lu = glow("lu", "#7dffc4", 4.0)
    g = empty("g", root); ball("corp", .40, (0, 0, 0), al, g, (1, 1.08, .8), 48); body("spinare", [(-.46, .02, .02, .12), (-.38, .15, .10, .18), (-.24, .19, .12, .22), (-.14, .06, .04, .26)], ver, g, n=14, m=22); tube("rama", [(.16, .28), (.30, .295), (.36, .28), (.37, .235)], au, g, (0, .10, 0), axis="Z", m=48); tube("orb", [(.375, .235), (.395, .15), (.402, .01)], inc, g, (0, .10, 0), axis="Z", m=48)
    for q in (-1, 1):
        plate("ar", [(q * .32, .10), (q * .62, .22), (q * .86, .04), (q * .78, -.20), (q * .58, -.16), (q * .34, -.18)], -.02, .08, ver, g, bevel=.03, top=.8); plate("lin", [(q * .42, .06), (q * .62, .12), (q * .76, .0), (q * .72, -.05), (q * .60, .05), (q * .42, .0)], .075, .10, lu, g, bevel=.004)
        for k in range(6): u = k / 5; ball("ant", .026 * (1 - .4 * u), (q * (.14 + .12 * u), .36 + .28 * u, .14 + .08 * u), inc, g, seg=12)
        ball("bec", .055, (q * .27, .68, .23), lu, g, seg=16)
    tube("jet", [(-.52, .11), (-.44, .13), (-.38, .12)], inc, g, (0, 0, -.02), m=24)
    for k in range(5): g.rotation_euler = (math.radians(-10), math.radians(-28 + 14 * k), 0); randeaza(f"pip.{k}", 64, 56)
