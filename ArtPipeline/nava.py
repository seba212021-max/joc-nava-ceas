"""Nava „Scânteia”: model, viraj, deschidere pentru ultimată, tunuri separate pentru recul."""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

W, H = 136, 144               # celula din atlas, în pixeli
BANKS, OPENS = 21, 7          # cadre de viraj, trepte de deschidere
MAX_BANK = 34.0
PITCH = -16.0                 # nava se vede puțin din spate


def build():
    root = empty("root"); roll = empty("roll", root)
    acc = lambda n, ax, y, z: n.math("MULTIPLY", n.math("GREATER_THAN", y, 0.55), n.math("LESS_THAN", n.math("ABSOLUTE", n.math("SUBTRACT", y, 0.93)), 0.085))
    white = hull("alb", "#b9c3d3", metal=0.35, rough=0.25, panel=0.40, accent="#c98a35", accent_mask=acc, wear=0.35, line=0.62)
    def tip(n, ax, y, z): return n.math("MULTIPLY", n.math("GREATER_THAN", ax, 1.02), n.math("LESS_THAN", ax, 1.17))
    wingm = hull("aripa", "#9fabc0", metal=0.45, rough=0.27, panel=0.30, accent="#c98a35", accent_mask=tip, wear=0.4, line=0.62, seed=0.07)
    navy = hull("bleu", "#103a8c", metal=0.5, rough=0.24, panel=0.30, wear=0.16, line=0.5, seed=0.2)
    dark = hull("grafit", "#2b313d", metal=0.85, rough=0.34, panel=0.22, wear=0.7, line=0.6, seed=0.13)
    gold = plain("auriu", "#d9a24a", 1.0, 0.24)
    steel = plain("otel", "#8d99ac", 1.0, 0.3)
    glass = plain("cabina", "#04131f", 0.25, 0.04, 1.0)
    cyan = glow("cian", "#4fe3ff", 5.5); core = glow("miez", "#6fe6ff", 4.5)
    P = {}
    # fuzelaj: bot lung, talie, spate lat
    body("fuzelaj", [(-1.42, .20, .17, .02), (-1.15, .33, .26, .03), (-.55, .37, .33, .04), (.05, .31, .33, .04), (.65, .235, .26, .02), (1.25, .15, .165, -.01), (1.72, .07, .075, -.035), (1.86, .012, .015, -.045)], white, roll)
    # chila bleumarin de dedesubt, vizibilă pe margini
    body("chila", [(-1.3, .30, .12, -.10), (-.6, .47, .15, -.10), (.1, .43, .14, -.10), (.75, .27, .10, -.09), (1.35, .13, .06, -.07), (1.5, .03, .02, -.07)], navy, roll, e=2.8)
    # cabina
    body("rama", [(.02, .02, .02, .30), (.12, .125, .09, .285), (.42, .165, .125, .235), (.80, .115, .10, .175), (1.02, .02, .02, .15)], gold, roll, n=26, m=28, e=2.1)
    body("sticla", [(.07, .02, .02, .325), (.16, .10, .085, .315), (.44, .138, .145, .262), (.78, .092, .11, .20), (.97, .015, .015, .16)], glass, roll, n=26, m=28, e=2.0)
    for i in range(7):
        y = -.94 + i * .135
        plate("coasta", [(-.13, y), (.13, y), (.13, y + .035), (-.13, y + .035)], .30, .468 - abs(i - 3) * .008, dark, roll, bevel=.008, top=.9)
    body("sant", [(-1.12, .02, .02, .28), (-1.0, .17, .10, .29), (-.5, .20, .115, .30), (-.06, .15, .10, .30), (.02, .02, .02, .29)], dark, roll, n=20, m=20)
    # canarde
    for s in (-1, 1):
        c = empty(f"canard{s}", roll, (s * .17, .98, .0)); P[f"canard{s}"] = c
        plate("cn", [(0, .16), (s * .10, .13), (s * .40, -.12), (s * .43, -.24), (s * .36, -.23), (0, -.10)], -.018, .022, navy, c, bevel=.012, top=.94)
    # creasta: două plăci care se desfac și descoperă miezul
    core_o = body("miez", [(-1.04, .02, .02, .30), (-.92, .10, .08, .33), (-.45, .12, .10, .345), (-.12, .08, .07, .345), (-.02, .01, .01, .33)], core, roll, n=20, m=20)
    for s in (-1, 1):
        g = empty(f"creasta{s}", roll); P[f"creasta{s}"] = g
        plate("cr", [(s * .012, .02), (s * .075, -.02), (s * .19, -.42), (s * .21, -.95), (s * .12, -1.20), (s * .012, -1.14)], .28, .49, navy, g, bevel=.03, top=.84)
        plate("cr2", [(s * .03, -.10), (s * .06, -.16), (s * .10, -.60), (s * .03, -.62)], .48, .51, gold, g, bevel=.012, top=.9)
    # prize de aer
    for s in (-1, 1):
        plate("priza", [(s * .25, .42), (s * .40, .30), (s * .47, -.35), (s * .40, -.62), (s * .27, -.55)], -.02, .27, white, roll, bevel=.045, top=.82)
        plate("gura", [(s * .27, .44), (s * .39, .335), (s * .40, .27), (s * .27, .36)], .02, .20, dark, roll, bevel=.01)
        plate("fanta", [(s * .325, .10), (s * .352, .08), (s * .385, -.40), (s * .355, -.42)], .262, .285, cyan, roll, bevel=.004)
    # motoare
    for s in (-1, 1):
        at = (s * .235, 0, .03)
        tube("motor", [(-.72, .10), (-.80, .165), (-1.18, .19), (-1.42, .165), (-1.50, .150), (-1.50, .118), (-1.40, .105)], dark, roll, at)
        tube("inel", [(-1.20, .195), (-1.22, .205), (-1.27, .205), (-1.29, .193)], gold, roll, at)
        tube("jar", [(-1.43, .108), (-1.44, .02)], core, roll, at)
        # derive
        d = plate("deriva", [(s * .30, -.78), (s * .325, -.78), (s * .325, -1.55), (s * .30, -1.62)], .10, .48, navy, roll, bevel=.012, top=.80); d.rotation_euler = (0, math.radians(s * 16), 0)
    # conducte de energie, vizibile doar când aripile se desprind
    for s in (-1, 1):
        for y in (-.02, -.34, -.66): tube("conducta", [(s * .30, .035), (s * .66, .035)], cyan, roll, (0, y, -.01), axis="X", m=16)
        plate("lonjeron", [(s * .28, .10), (s * .62, .02), (s * .62, -.80), (s * .28, -.78)], -.07, -.035, dark, roll, bevel=.01)
    # aripi
    for s in (-1, 1):
        g = empty(f"aripa{s}", roll, (s * .34, -.35, 0)); P[f"aripa{s}"] = g
        q = lambda x, y: (x - .34, y + .35)
        def w(name, prof, mat, **k): return wing(name, [(x - .34, le + .35, te + .35, th, z) for x, le, te, th, z in prof], mat, g, side=s, **k)
        w("ar", [(.30, .46, -.86, .085, .02), (.62, .10, -.90, .07, .015), (1.00, -.24, -.98, .055, .0), (1.32, -.46, -1.06, .038, -.02), (1.52, -.50, -1.10, .02, -.03)], wingm)
        # muchia de atac, bleumarin
        w("muchie", [(.36, .455, .16, .10, .02), (.64, .13, -.12, .082, .015), (1.00, -.21, -.40, .064, .0), (1.26, -.41, -.55, .045, -.017)], navy)
        plate("pl1", [(s * (.46 - .34), .35 + .10), (s * (.70 - .34), .35 - .10), (s * (.70 - .34), .35 - .42), (s * (.46 - .34), .35 - .34)], .07, .112, white, g, bevel=.018, top=.93)
        plate("pl2", [(s * (.90 - .34), .35 - .28), (s * (1.24 - .34), .35 - .50), (s * (1.24 - .34), .35 - .70), (s * (.90 - .34), .35 - .56)], .045, .085, white, g, bevel=.018, top=.93)
        plate("pl3", [(s * (.50 - .34), .35 - .53), (s * (1.02 - .34), .35 - .70), (s * (1.02 - .34), .35 - .82), (s * (.50 - .34), .35 - .72)], .05, .082, navy, g, bevel=.014, top=.95)
        # vârful întors înainte: semnul Scânteii
        t = plate("varf", [(s * (1.42 - .34), .35 - .98), (s * (1.50 - .34), .35 - 1.12), (s * (1.60 - .34), .35 - .90), (s * (1.565 - .34), .35 - .12), (s * (1.50 - .34), .35 + .10), (s * (1.455 - .34), .35 - .20)], -.075, .055, navy, g, bevel=.022, top=.86)
        plate("varf2", [(s * (1.50 - .34), .35 - .72), (s * (1.535 - .34), .35 - .70), (s * (1.525 - .34), .35 - .22), (s * (1.50 - .34), .35 - .20)], .05, .068, cyan, g, bevel=.004)
        # flaps
        fl = empty(f"flaps{s}", g, (s * .52, .35 - .86, .015)); P[f"flaps{s}"] = fl
        plate("fl", [(-s * .24, .03), (s * .36, -.055), (s * .36, -.20), (-s * .24, -.165)], -.028, .028, dark, fl, bevel=.012)
        # linia de lumină de pe aripă
        plate("linie", [(s * (.52 - .34), .35 - .44), (s * (.98 - .34), .35 - .62), (s * (.98 - .34), .35 - .648), (s * (.52 - .34), .35 - .468)], .072, .090, cyan, g, bevel=.003)
        # carcasa tunului
        body("carcasa", [(-.62, .02, .02, .06), (-.55, .075, .075, .06), (-.2, .095, .10, .06), (.22, .085, .09, .055), (.34, .06, .06, .05)], dark, g, n=20, m=24, e=2.6).location = (s * (.80 - .34), .35 - .10, .02)
    # țevile: randate separat, ca să aibă recul
    T = []
    for s in (-1, 1):
        g = P[f"aripa{s}"]; at = (s * (.80 - .34), .35, .075)
        T.append(tube("teava", [(-.10, .046), (.34, .044), (.36, .056), (.50, .056), (.52, .040), (.52, .020), (.46, .018)], steel, g, at))
        T.append(tube("teava2", [(.10, .052), (.12, .060), (.20, .060), (.22, .052)], gold, g, at))
    return root, roll, P, T


def pose(root, roll, P, bank, op):
    """bank în -1…1 (pozitiv = spre dreapta), op în 0…1."""
    b = math.radians(MAX_BANK) * bank
    root.rotation_euler = (math.radians(PITCH), 0, 0); roll.rotation_euler = (0, b, 0)
    e = op * op * (3 - 2 * op)
    for s in (-1, 1):
        g = P[f"aripa{s}"]
        g.location = (s * (.34 + .185 * e), -.35 + .13 * e, .03 * e)
        g.rotation_euler = (0, math.radians(-s * 5 * e - 4 * s * s * bank * .0), math.radians(s * 17 * e))
        P[f"flaps{s}"].rotation_euler = (math.radians(26 * s * bank + 20 * e), 0, 0)
        P[f"canard{s}"].rotation_euler = (math.radians(-20 * s * bank + 8 * e), 0, math.radians(-s * 10 * e))
        c = P[f"creasta{s}"]; c.location = (s * .19 * e, -.04 * e, .0); c.rotation_euler = (0, math.radians(s * 30 * e), 0)
    bpy.context.view_layer.update()


def anchors(root, P):
    """Unde cad gurile de foc, motoarele și vârfurile aripilor, în pixeli față de centrul celulei."""
    def at(o, v): p = o.matrix_world @ Vector(v); return [round(p.x * PX, 2), round(p.y * PX, 2)]
    r = bpy.data.objects["roll"]
    return {"tun": [at(P[f"aripa{s}"], (s * .46, .87, .075)) for s in (-1, 1)], "motor": [at(r, (s * .235, -1.47, .03)) for s in (-1, 1)],
            "varf": [at(P[f"aripa{s}"], (s * 1.18, -.70, 0)) for s in (-1, 1)], "bot": at(r, (0, 1.86, -.04)), "miez": at(r, (0, -.5, .35))}


if __name__ == "__main__":
    out = sys.argv[1]; sel = [tuple(map(int, q.split(","))) for q in sys.argv[2].split()] if len(sys.argv) > 2 else None
    os.makedirs(out, exist_ok=True); s = reset(); studio(.62); root, roll, P, T = build(); camera(W, H)
    table = {}
    for o in range(OPENS):
        for b in range(BANKS):
            if sel and (b, o) not in sel: continue
            pose(root, roll, P, 2 * b / (BANKS - 1) - 1, o / (OPENS - 1)); table[f"{b},{o}"] = anchors(root, P)
            for t in T: t.hide_render = True
            if os.environ.get("RANITA"): c, m = bake(shot()); np.savez_compressed(f"{out}/ranit_{b}_{o}.npz", c=c, m=m); continue
            c, m = bake(shot()); np.savez_compressed(f"{out}/corp_{b}_{o}.npz", c=c, m=m)
            hid = [x for x in bpy.data.objects if x.type == "MESH" and x not in T and not x.hide_render]
            for t in T: t.hide_render = False
            for x in hid: x.is_holdout = False; x.hide_render = True
            c, m = bake(shot()); np.savez_compressed(f"{out}/tun_{b}_{o}.npz", c=c, m=m)
            for x in hid: x.hide_render = False
    if not os.environ.get("RANITA"): json.dump(table, open(f"{out}/ancore_{os.getpid()}.json", "w"))
