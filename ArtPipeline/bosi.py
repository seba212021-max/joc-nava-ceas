"""Boșii: câte o pagină pe familie. Corpul are 8 cadre de deschidere; fiecare piesă are varianta întreagă și cea ruptă („_x”).
bosi.py <iesire> <familie> [cadre]   Coordonatele sunt ale bossului: originea = centrul corpului, 1 unitate = 26,24 puncte pe ecran."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from inamici import boss_corp, boss_brat, mats

K = 1.64
R = math.radians


def palet(a, b, c, lum, lum2, pl, foc=1.0, trepte=(.18, .45, .68, .92), vine=1.9):
    """Materialele unei familii: carcasă, accent, umbră, lumini și plasmă."""
    M = mats()
    M["graf"] = hull("bg", a, metal=.75, rough=.28, panel=.20, wear=.5, line=.55); M["carm"] = hull("bc", b, metal=.5, rough=.24, panel=.22, wear=.3, line=.5, seed=.05); M["negru"] = hull("bn", c, metal=.75, rough=.34, panel=.14, wear=.45, line=.5, seed=.11)
    M["roz"] = glow("br", lum, 2.3 * foc); M["roz2"] = glow("br2", lum2, 3.0 * foc)
    n = N("bpl"); o = n("ShaderNodeTexCoord").outputs["Object"]; ns = n("ShaderNodeTexNoise", {"Vector": o, "Scale": 5.0, "Detail": 5.0, "Distortion": 1.8}).outputs[0]
    fa = n("ShaderNodeLayerWeight", {0: .35}).outputs["Facing"]; q = n.math("SUBTRACT", n.math("MULTIPLY", ns, vine), n.math("MULTIPLY", fa, .75)); k = [lin(x) for x in pl]
    e = n("ShaderNodeEmission", {0: n.ramp(q, list(zip(trepte, k))), 1: 1.5 * foc}); n("ShaderNodeOutputMaterial", {0: e.outputs[0]}); M["plasma"] = n.m
    return M


PAL = {
    "matca": ("#5a4636", "#a3185a", "#1c1418", "#ff3fa0", "#ffb3dc", ["#2a0018", "#c0106a", "#ff5fb0", "#fff0f8"]),
    "secera": ("#a9a49c", "#8e1022", "#181519", "#ff2a3c", "#ffb0a8", ["#200004", "#c00a18", "#ff4038", "#fff0ea"]),
    "furtuna": ("#343841", "#c2560f", "#101216", "#ff7a1a", "#ffd9a0", ["#2a0a00", "#d04400", "#ff9a30", "#fff6e0"]),
    "titan": ("#6b6252", "#b8791c", "#1a1713", "#ff8c1f", "#ffe0a0", ["#2c0c00", "#d44a00", "#ffa238", "#fff4d8"]),
    "leviatan": ("#433049", "#b02a6c", "#160f1a", "#ff4a8c", "#ffc0d8", ["#240010", "#b81050", "#ff5c98", "#fff0f6"]),
    "gemenii": ("#3a3230", "#c8901e", "#100d0c", "#ff5a1f", "#ffd080", ["#380800", "#e03c00", "#ffa030", "#fffbe0"]),
    "neagra": ("#17151c", "#c39a3c", "#0a090c", "#ff2448", "#ffb8a0", ["#1c0008", "#b8001c", "#ff3a50", "#fff0ea"]),
}


def oglinda(P, s): return [(s * x, y) for x, y in P]
def inelul(M, r, R0, R1, z0, z1, mat, m=72): tube("in", [(z0, R0), (z0 - .01, (R0 + R1) / 2), (z0, R1), (z1, R1 - .01), (z1 + .012, (R0 + R1) / 2), (z1, R0 + .01), (z0, R0)], mat, r, axis="Z", m=m, cap=False)
def arc(R0, R1, a0, a1, n=14, sx=1, sy=1): L = [a0 + (a1 - a0) * k / n for k in range(n + 1)]; return [(sx * R1 * math.cos(R(a)), sy * R1 * math.sin(R(a))) for a in L] + [(sx * R0 * math.cos(R(a)), sy * R0 * math.sin(R(a))) for a in reversed(L)]
def prindere(M, r, a, b, g=.09):
    """Brațe scurte, în oglindă, de la corp spre piesele de jos."""
    dx, dy = b[0] - a[0], b[1] - a[1]; l = math.hypot(dx, dy); nx, ny = -dy / l * g, dx / l * g
    for s in (-1, 1): plate("prd", oglinda([(a[0] + nx, a[1] + ny), (b[0] + nx * .7, b[1] + ny * .7), (b[0] - nx * .7, b[1] - ny * .7), (a[0] - nx, a[1] - ny)], s), -.10, .04, M["negru"], r, bevel=.02, top=.9)
def ars(M, r, P, z0=-.10, z1=.10):
    """Ciotul: marginea ruptă, neagră, cu jar."""
    plate("cx", P, z0, z1, M["negru"], r, bevel=.03, top=.82); cx = sum(p[0] for p in P) / len(P); cy = sum(p[1] for p in P) / len(P)
    plate("jx", [(cx + (x - cx) * .42, cy + (y - cy) * .42) for x, y in P], z1 - .02, z1 + .012, M["roz2"], r, bevel=.004)
def tun(M, r, x, y, l, g, z=.10):
    """Țeavă în jos de lungime l și grosime g."""
    tube("t", [(0, g), (-l * .42, g), (-l * .46, g * .8), (-l * .82, g * .72), (-l * .84, g * .95), (-l, g * .95), (-l - .01, g * .6), (-l * .92, g * .5)], M["negru"], r, (x, y, z), m=26); tube("ti", [(-l * .45, g * 1.02), (-l * .47, g * 1.1), (-l * .53, g * 1.1), (-l * .55, g * 1.02)], M["aur"], r, (x, y, z), m=26)


# ---------- Matca: un stup lat, cu celule care se deschid ----------
def matca(M, r, op):
    prindere(M, r, (.55, -.55), (.82, -1.12))
    body("corp", [(-.98, .16, .10, 0), (-.70, .66, .24, 0), (-.20, 1.12, .34, 0), (.30, 1.16, .34, 0), (.78, .74, .26, 0), (1.08, .20, .12, 0)], M["graf"], r, n=36, m=56, e=2.6)
    for k in range(5):
        y = .82 - k * .36; w = [.62, .98, 1.10, 1.0, .66][k]; plate("sol", [(-w, y), (0, y - .16), (w, y), (w * .94, y - .10), (0, y - .27), (-w * .94, y - .10)], .16, [.33, .40, .42, .40, .32][k], M["carm"], r, bevel=.025, top=.93)
    for i, (x, y) in enumerate([(0, .02), (-.44, .20), (.44, .20), (-.44, -.24), (.44, -.24), (0, .46), (0, -.44)]):
        q = .20 if i else .26; inelul(M, r, q * .80, q * 1.12, .28, .44, M["negru"], 6); ball("ou", q * (.62 + .30 * op), (x, y, .36 + .05 * op), M["plasma"], r, (1, 1, .55)) if i == 0 else ball("ou", q * (.50 + .34 * op), (x, y, .36), M["roz"] if i % 2 else M["plasma"], r, (1, 1, .5))
        for o in bpy.data.objects:
            if o.name.startswith("in") and o.location.length == 0 and "pus" not in o: o.location = (x, y, 0); o["pus"] = 1
    for s in (-1, 1):
        plate("bratul", oglinda([(1.0, .22), (1.46, .16), (1.46, -.10), (1.0, -.16)], s), -.10, .08, M["negru"], r, bevel=.03, top=.9)
        plate("creasta", oglinda([(.30, 1.0), (.62, 1.46), (.70, 1.40), (.62, .86)], s), -.06, .10, M["carm"], r, bevel=.03, top=.85)
        tube("ant", [(0, .03), (.42, .015)], M["roz"], r, (s * .16, 1.02, .04), m=12)
def matca_sac(M, r, s, x):
    if x: ars(M, r, oglinda([(-.36, .26), (.0, .34), (.12, .06), (-.04, -.12), (-.36, -.16)], s)); return
    body("sac", [(-.62, .10, .08, 0), (-.40, .34, .24, 0), (.02, .46, .30, 0), (.36, .34, .24, 0), (.52, .12, .10, 0)], M["graf"], r, n=22, m=36)
    for k in range(3): plate("s", [(-.40, .26 - k * .28), (0, .14 - k * .28), (.40, .26 - k * .28), (.36, .18 - k * .28), (0, .05 - k * .28), (-.36, .18 - k * .28)], .12, .33, M["carm"], r, bevel=.02, top=.92)
    for a, b in ((-.17, -.10), (.17, -.10), (0, -.36), (0, .16)): ball("o", .10, (a, b, .26), M["roz2"], r, (1, 1, .6))
def matca_ac(M, r, x):
    if x: ars(M, r, [(-.26, .30), (.26, .30), (.18, -.02), (.02, .08), (-.16, -.06)]); return
    body("ac", [(-.78, .015, .015, .02), (-.44, .10, .09, .02), (0, .26, .20, .02), (.34, .24, .18, 0)], M["negru"], r, n=24, m=30)
    for s in (-1, 1): plate("a", oglinda([(.10, .22), (.38, .10), (.30, -.24), (.16, -.42), (.20, -.10)], s), -.04, .14, M["carm"], r, bevel=.025, top=.9)
    plate("l", [(-.03, .20), (.03, .20), (.012, -.50), (-.012, -.50)], .17, .235, M["roz2"], r, bevel=.004)
def matca_mina(M, r, s, x):
    if x: ars(M, r, oglinda([(-.40, .22), (-.02, .26), (.04, -.02), (-.40, -.10)], s)); return
    plate("g", oglinda([(-.62, .12), (0, .10), (0, -.08), (-.62, -.06)], s), -.09, .04, M["negru"], r, bevel=.02); inelul(M, r, .26, .40, -.10, .16, M["graf"], 6); ball("b", .27, (0, 0, .06), M["negru"], r, (1, 1, .7)); ball("l", .13, (0, -.02, .20), M["roz2"], r, (1, 1, .6))
    for k in range(6): a = R(60 * k + 30); g = empty("g", r); g.rotation_euler = (0, 0, a); plate("d", [(.36, -.06), (.52, 0), (.36, .06)], -.02, .10, M["carm"], g, bevel=.012, top=.8)
def matca_falca(M, r, s, x):
    if x: ars(M, r, oglinda([(-.16, .24), (.14, .26), (.10, 0), (-.10, .04)], s)); return
    plate("f", oglinda([(-.14, .32), (.18, .34), (.28, .0), (.14, -.42), (-.10, -.62), (.02, -.28), (.0, .02)], s), -.08, .14, M["carm"], r, bevel=.035, top=.88); plate("l", oglinda([(.08, .18), (.14, .18), (.17, -.04), (.08, -.32), (.09, -.04)], s), .13, .155, M["roz2"], r, bevel=.004)


# ---------- Secera: craniu îngust, lame lungi ----------
def secera(M, r, op):
    prindere(M, r, (.45, -.30), (.88, -.86))
    body("cr", [(-1.16, .10, .12, 0), (-.80, .34, .26, 0), (-.20, .58, .38, 0), (.36, .62, .38, 0), (.86, .36, .26, 0), (1.30, .06, .08, 0)], M["graf"], r, n=36, m=48, e=2.3)
    for s in (-1, 1):
        plate("tamp", oglinda([(.20, .92), (.52, .62), (.68, .10), (.54, -.40), (.34, -.52), (.42, -.02), (.30, .46)], s), .10, .36, M["carm"], r, bevel=.03, top=.9)
        plate("orb", oglinda([(.10, .02 + .03 * op), (.36, .22 + .05 * op), (.40, .02), (.22, -.20 - .06 * op), (.10, -.14)], s), .24, .42, M["negru"], r, bevel=.02, top=.95); plate("och", oglinda([(.14, .02), (.32, .12 + .05 * op), (.33, .02), (.21, -.11 - .05 * op), (.14, -.08)], s), .41, .435 + .03 * op, M["plasma"], r, bevel=.006)
        plate("dinte", oglinda([(.06, -.78 - .06 * op), (.20, -.70 - .02 * op), (.18, -1.06 - .10 * op), (.10, -1.30 - .12 * op)], s), -.02, .16, M["otel"], r, bevel=.02, top=.8)
        plate("um", oglinda([(.56, .34), (1.18, .52), (1.24, .20), (.60, -.08)], s), -.10, .10, M["negru"], r, bevel=.03, top=.92); plate("uml", oglinda([(.72, .26), (1.10, .38), (1.11, .33), (.72, .20)], s), .095, .115, M["roz"], r, bevel=.004)
    plate("cr", [(-.05, 1.36), (.05, 1.36), (.09, .30), (0, .12), (-.09, .30)], .22, .50, M["carm"], r, bevel=.02, top=.7)
    ball("gura", .16 + .10 * op, (0, -.56, .24), M["plasma"], r, (1, .8, .6))
def secera_lama(M, r, s, x):
    if x: ars(M, r, oglinda([(-.66, .30), (-.22, .42), (-.12, .18), (-.34, .04), (-.62, .02)], s)); return
    P = [(-.70, .30), (-.20, .62), (.32, .62), (.70, .28), (.84, -.30), (.74, -.92), (.60, -1.30), (.60, -.72), (.44, -.24), (.10, .06), (-.34, .14), (-.68, .04)]
    plate("lama", oglinda(P, s), -.07, .09, M["graf"], r, bevel=.04, top=.95); plate("muchie", oglinda([(.60, -1.24), (.56, -.70), (.40, -.22), (.08, .06), (-.30, .14), (-.06, .20), (.18, .14), (.52, -.18), (.66, -.66)], s), .08, .13, M["roz"], r, bevel=.006)
    plate("sp", oglinda([(-.60, .28), (-.16, .54), (.28, .54), (.60, .26), (.30, .34), (-.10, .32)], s), .08, .18, M["carm"], r, bevel=.02, top=.9); tube("ax", [(-.06, .16), (.12, .18), (.18, .14), (.20, .06)], M["aur"], r, (-.36 * s, .22, .06), axis="Z", m=30)
def secera_ochi(M, r, x):
    if x: ars(M, r, [(-.20, .28), (.20, .30), (.14, .02), (-.02, .10), (-.16, .0)]); return
    plate("g", [(-.10, .44), (.10, .44), (.10, .10), (-.10, .10)], -.06, .08, M["negru"], r, bevel=.02); inelul(M, r, .24, .36, -.08, .16, M["graf"], 40); ball("o", .25, (0, 0, .04), M["sticla"], r, (1, 1, .8)); ball("i", .14, (0, -.03, .19), M["roz2"], r, (1, 1, .5))
    for a in (210, 270, 330): g = empty("g", r); g.rotation_euler = (0, 0, R(a)); plate("d", [(.32, -.07), (.58, 0), (.32, .07)], -.03, .12, M["carm"], g, bevel=.015, top=.8)
def secera_mica(M, r, s, x):
    if x: ars(M, r, oglinda([(-.16, .30), (.12, .30), (.10, .06), (-.08, .02)], s)); return
    plate("l", oglinda([(-.16, .40), (.16, .40), (.28, .02), (.20, -.46), (.02, -.80), (.06, -.34), (-.02, .0)], s), -.05, .10, M["graf"], r, bevel=.03, top=.92); plate("m", oglinda([(.03, -.74), (.08, -.32), (.01, .02), (.08, .02), (.15, -.32)], s), .09, .125, M["roz"], r, bevel=.004); plate("c", oglinda([(-.10, .36), (.12, .36), (.18, .10), (-.03, .10)], s), .09, .17, M["carm"], r, bevel=.02, top=.9)
def secera_disc(M, r, x):
    for k in range(4): g = empty("g", r); g.rotation_euler = (0, 0, R(90 * k)); plate("l", [(.10, .10), (.34, .20), (.56, .10), (.62, -.12), (.44, .02), (.20, -.02)], -.03, .06, M["graf"] if k % 2 else M["carm"], g, bevel=.015, top=.92)
    tube("c", [(-.08, .18), (.10, .20), (.15, .15), (.16, .06)], M["negru"], r, axis="Z", m=30); ball("o", .10, (0, 0, .14), M["roz2"], r, (1, 1, .6))


# ---------- Furtuna: inel deschis, cu miez suspendat și bobine ----------
def furtuna(M, r, op):
    prindere(M, r, (.70, -.72), (.98, -1.12))
    inelul(M, r, .82, 1.16, -.16, .16, M["graf"]); inelul(M, r, .78, .84, -.06, .10, M["roz"]); inelul(M, r, .96, 1.02, .155, .185, M["aur"])
    for k in range(8):
        g = empty("g", r); g.rotation_euler = (0, 0, R(45 * k + 22.5)); plate("b", [(.78, -.17), (1.24, -.20), (1.24, .20), (.78, .17)], -.12, .24, M["carm"] if k % 2 else M["negru"], g, bevel=.035, top=.9)
        plate("l", [(.92, -.03), (1.14, -.03), (1.14, .03), (.92, .03)], .235, .255, M["roz2"], g, bevel=.004)
        t = .30 + .16 * op; plate("cl", [(.80, -.07), (.80, .07), (t + .10, .05), (t, 0), (t + .10, -.05)], -.02, .12, M["otel"], g, bevel=.015, top=.85)
    ball("miez", .30 + .13 * op, (0, 0, .06), M["plasma"], r, (1, 1, .7))
    for s in (-1, 1): plate("br", oglinda([(1.10, .26), (1.56, .22), (1.56, -.02), (1.10, -.08)], s), -.10, .06, M["negru"], r, bevel=.03, top=.9)
def bobina(M, r, x, h=1.0):
    if x: ars(M, r, [(-.26, .30), (.24, .34), (.20, .06), (.0, .12), (-.18, .02)]); return
    tube("ax", [(-.62 * h, .05), (-.56 * h, .14), (.42, .16), (.48, .10)], M["negru"], r, (0, 0, .04), m=26)
    for k in range(4): y = .30 - k * .22 * h; tube("sp", [(-.055, .20), (-.05, .30), (0, .33), (.05, .30), (.055, .20)], M["carm"] if k % 2 == 0 else M["graf"], r, (0, y, .04), m=36); tube("lu", [(-.075 - .02, .185), (-.075, .20), (-.12, .20), (-.125, .185)], M["roz"], r, (0, y, .04), m=30)
    ball("v", .15, (0, -.66 * h, .06), M["roz2"], r)
def glob(M, r, x):
    ball("g", .24, (0, 0, .02), M["plasma"], r); inelul(M, r, .30, .37, -.05, .06, M["aur"], 44)
    for k in range(3): g = empty("g", r); g.rotation_euler = (0, 0, R(120 * k + 90)); plate("c", [(.28, -.11), (.50, -.05), (.50, .05), (.28, .11)], -.08, .14, M["graf"], g, bevel=.02, top=.85)
def furtuna_varf(M, r, x):
    if x: ars(M, r, [(-.34, .28), (.34, .30), (.24, .02), (.04, .10), (-.24, -.02)]); return
    plate("p", [(-.42, .36), (.42, .36), (.34, .0), (.14, -.24), (-.14, -.24), (-.34, .0)], -.12, .16, M["graf"], r, bevel=.045, top=.9); plate("a", [(-.24, .28), (.24, .28), (.18, .04), (-.18, .04)], .15, .22, M["carm"], r, bevel=.02, top=.9); tun(M, r, 0, -.12, .52, .15); ball("o", .09, (0, .16, .22), M["roz2"], r, (1, 1, .6))


# ---------- Straja: piesele evoluțiilor; corpul și brațele sunt în inamici.py ----------
def straja_bot(M, r, x):
    if x: ars(M, r, [(-.36, .26), (.36, .28), (.26, .0), (.02, .08), (-.24, -.02)]); return
    plate("c", [(-.44, .34), (.44, .34), (.40, -.10), (.22, -.40), (-.22, -.40), (-.40, -.10)], -.12, .16, M["graf"], r, bevel=.045, top=.9); plate("p", [(-.30, .28), (.30, .28), (.28, .10), (-.28, .10)], .15, .22, M["carm"], r, bevel=.02)
    for a, b in ((-.20, -.02), (.20, -.02), (0, -.20)): tube("s", [(.12, .115), (.20, .12), (.205, .09), (.16, .08)], M["negru"], r, (a, b, 0), axis="Z", m=22, cap=False); ball("v", .07, (a, b, .18), M["roz2"], r, (1, 1, .7))
def straja_lama(M, r, x):
    for k in range(3): g = empty("g", r); g.rotation_euler = (0, 0, R(120 * k)); plate("l", [(.08, .12), (.30, .24), (.58, .10), (.40, .04), (.24, -.04), (.10, -.08)], -.03, .07, M["carm"], g, bevel=.018, top=.92)
    tube("c", [(-.08, .17), (.10, .19), (.15, .14), (.16, .05)], M["graf"], r, axis="Z", m=30); ball("o", .095, (0, 0, .14), M["roz2"], r, (1, 1, .6))
def straja_umar(M, r, s, x):
    plate("g", oglinda([(-.62, .16), (-.10, .14), (-.10, -.10), (-.62, -.06)], s), -.10, .03, M["negru"], r, bevel=.02)
    if x: ars(M, r, oglinda([(-.26, .30), (.06, .34), (.10, .06), (-.26, -.08)], s)); return
    plate("c", oglinda([(-.26, .44), (.14, .56), (.40, .20), (.36, -.24), (.10, -.42), (-.24, -.30)], s), -.12, .15, M["carm"], r, bevel=.05, top=.88); plate("n", oglinda([(-.16, .28), (.10, .36), (.26, .12), (.22, -.14), (-.14, -.18)], s), .14, .20, M["graf"], r, bevel=.025, top=.9); tun(M, r, .06 * s, -.10, .66, .13); plate("l", oglinda([(-.06, .22), (.02, .24), (.04, -.06), (-.05, -.08)], s), .195, .215, M["roz"], r, bevel=.004)


# ---------- Titan (25): cuirasat lat, cu un cuptor în mijloc ----------
def titan(M, r, op):
    plate("punte", [(-1.50, .30), (-1.20, .74), (-.50, .98), (.50, .98), (1.20, .74), (1.50, .30), (1.36, -.34), (.86, -.70), (-.86, -.70), (-1.36, -.34)], -.22, .16, M["graf"], r, bevel=.07, top=.94)
    plate("pod", [(-.92, .62), (.92, .62), (1.06, .10), (.78, -.46), (-.78, -.46), (-1.06, .10)], .15, .30, M["negru"], r, bevel=.05, top=.93)
    for k in range(4):   # clapele cuptorului se dau în lături
        s = -1 if k % 2 else 1; y = .12 if k < 2 else -.30; d = .30 * op; plate("cl", [(s * (.02 + d), y + .38), (s * (.52 + d), y + .32), (s * (.56 + d), y), (s * (.02 + d), y)], .30, .42, M["carm"], r, bevel=.025, top=.93)
    ball("foc", .42, (0, .02, .16), M["plasma"], r, (1.05, .9, .42)); inelul(M, r, .54, .62, .29, .36, M["aur"])
    for s in (-1, 1):
        for k in range(3): plate("cos", oglinda([(.62 + k * .20, .90 - k * .10), (.76 + k * .20, .86 - k * .10), (.76 + k * .20, 1.22 - k * .14), (.62 + k * .20, 1.26 - k * .14)], s), -.06, .20 - k * .03, M["negru"], r, bevel=.02); plate("jar", oglinda([(.65 + k * .20, 1.12 - k * .13), (.73 + k * .20, 1.10 - k * .13), (.73 + k * .20, 1.19 - k * .14), (.65 + k * .20, 1.21 - k * .14)], s), .195 - k * .03, .215 - k * .03, M["roz"], r, bevel=.003)
        plate("ner", oglinda([(.90, .52), (1.22, .42), (1.16, -.14), (.92, -.30)], s), .28, .36, M["carm"], r, bevel=.03, top=.9)
        for k in range(4): plate("fer", oglinda([(1.24, .36 - k * .13), (1.36, .34 - k * .13), (1.36, .29 - k * .13), (1.24, .31 - k * .13)], s), .155, .175, M["roz2"], r, bevel=.003)
        plate("leg", oglinda([(1.40, .22), (2.2, .30), (2.2, .06), (1.36, -.10)], s), -.16, .02, M["negru"], r, bevel=.03, top=.92)
def titan_turn(M, r, s, x):
    if x: ars(M, r, [(-.36, .32), (.34, .36), (.38, .04), (.10, .12), (-.10, -.04), (-.38, .02)]); return
    tube("b", [(-.10, .46), (.10, .48), (.18, .42), (.20, .30)], M["graf"], r, axis="Z", m=8); plate("t", [(-.34, .30), (.34, .30), (.38, -.10), (.24, -.30), (-.24, -.30), (-.38, -.10)], .16, .34, M["carm"], r, bevel=.04, top=.88)
    for q in (-.15, .15): tun(M, r, q, -.18, .84, .11, .20)
    plate("l", [(-.16, .16), (.16, .16), (.16, .10), (-.16, .10)], .335, .355, M["roz2"], r, bevel=.004)
def titan_casa(M, r, s, x):
    if x: ars(M, r, oglinda([(-.40, .30), (.0, .36), (.14, .10), (-.06, -.06), (-.40, -.10)], s)); return
    plate("c", oglinda([(-.40, .40), (.26, .52), (.46, .26), (.44, -.34), (.18, -.56), (-.34, -.44)], s), -.14, .18, M["graf"], r, bevel=.06, top=.9)
    for i in range(2):
        for j in range(3): a, b = -.18 + i * .32, .20 - j * .26; tube("s", [(.12, .115), (.22, .12), (.225, .09), (.17, .085)], M["negru"], r, (s * a, b, 0), axis="Z", m=22, cap=False); ball("v", .07, (s * a, b, .19), M["roz"], r, (1, 1, .7))
    plate("m", oglinda([(.30, .30), (.40, .20), (.39, -.30), (.29, -.36)], s), .16, .24, M["carm"], r, bevel=.02)
def titan_poarta(M, r, x):
    if x: ars(M, r, [(-.56, .24), (.54, .26), (.44, .0), (.14, .08), (-.08, -.04), (-.46, .02)]); return
    plate("p", [(-.70, .28), (.70, .28), (.56, -.16), (.30, -.36), (-.30, -.36), (-.56, -.16)], -.12, .16, M["carm"], r, bevel=.05, top=.9); plate("n", [(-.50, .16), (.50, .16), (.40, -.12), (-.40, -.12)], .15, .20, M["negru"], r, bevel=.02)
    for k in range(5): plate("f", [(-.40 + k * .19, .10), (-.31 + k * .19, .10), (-.31 + k * .19, -.06), (-.40 + k * .19, -.06)], .195, .22, M["roz2"], r, bevel=.004)


# ---------- Leviatan (50): cap de fiară abisală, plăci suprapuse ----------
def leviatan(M, r, op):
    body("cap", [(-1.0, .30, .20, 0), (-.72, .74, .34, 0), (-.10, 1.30, .46, 0), (.44, 1.42, .44, 0), (.92, 1.02, .32, 0), (1.26, .30, .14, 0)], M["negru"], r, n=36, m=60, e=2.5)
    for k in range(6):
        y = 1.06 - k * .30; w = [.70, 1.12, 1.34, 1.30, 1.10, .82][k]; z = [.30, .40, .47, .49, .45, .36][k]
        plate("sol", [(-w, y - .06), (-w * .5, y + .08), (0, y + .13), (w * .5, y + .08), (w, y - .06), (w * .92, y - .22), (w * .46, y - .10), (0, y - .06), (-w * .46, y - .10), (-w * .92, y - .22)], .08, z, M["graf"] if k % 2 else M["carm"], r, bevel=.03, top=.9)
    for s in (-1, 1):
        for k, (x, y, q) in enumerate([(.42, -.30, .17), (.78, -.10, .12), (1.02, .16, .085)]): ball("oc", q * (1 + .22 * op), (s * x, y, .44 - k * .05), M["plasma"], r, (1, 1, .6)); tube("ple", [(.30 - k * .05, q * 1.35), (.40 - k * .05, q * 1.45), (.43 - k * .05, q * 1.2)], M["negru"], r, (s * x, y, .06), axis="Z", m=26, cap=False)
        plate("cn", oglinda([(.86, .84), (1.16, .66), (1.52, 1.10), (1.62, 1.52), (1.26, 1.22)], s), .0, .20, M["otel"], r, bevel=.035, top=.8)
        plate("gt", oglinda([(1.20, .28), (1.76, .16), (1.76, -.10), (1.16, -.12)], s), -.10, .10, M["negru"], r, bevel=.03, top=.9)
    d = .18 * op; plate("bot", [(-.58, -.72), (.58, -.72), (.42, -1.02 - d), (0, -1.14 - d), (-.42, -1.02 - d)], .0, .24, M["negru"], r, bevel=.04, top=.88); plate("gl", [(-.38, -.78), (.38, -.78), (.26, -.92 - d), (0, -.98 - d), (-.26, -.92 - d)], .235, .26, M["plasma"], r, bevel=.006)
def leviatan_inot(M, r, s, x):
    if x: ars(M, r, oglinda([(-.42, .30), (-.02, .40), (.10, .14), (-.10, .02), (-.42, -.06)], s)); return
    plate("i", oglinda([(-.42, .30), (.10, .62), (.62, .66), (.96, .40), (.70, .28), (.84, -.02), (.52, -.04), (.60, -.38), (.28, -.28), (.24, -.62), (-.10, -.34), (-.42, -.12)], s), -.07, .09, M["carm"], r, bevel=.03, top=.93)
    for a, b in (((-.30, .16), (.66, .50)), ((-.30, .08), (.60, .06)), ((-.28, .0), (.36, -.30))):
        dx, dy = b[0] - a[0], b[1] - a[1]; l = math.hypot(dx, dy); nx, ny = -dy / l * .035, dx / l * .035; plate("n", oglinda([(a[0] + nx, a[1] + ny), (b[0] + nx * .3, b[1] + ny * .3), (b[0] - nx * .3, b[1] - ny * .3), (a[0] - nx, a[1] - ny)], s), .085, .12, M["roz"], r, bevel=.004)
    tube("um", [(-.10, .24), (.12, .26), (.18, .20), (.20, .08)], M["graf"], r, (-.28 * s, .10, .02), axis="Z", m=30)
def leviatan_colt(M, r, s, x):
    if x: ars(M, r, oglinda([(-.16, .28), (.18, .30), (.14, .04), (-.04, .12)], s)); return
    body("c", [(-.86, .012, .012, 0), (-.50, .09, .09, .02), (-.05, .17, .16, .03), (.30, .20, .18, .02)], M["otel"], r, n=22, m=26).rotation_euler = (0, 0, R(-10 * s)); inelul(M, r, .16, .27, -.04, .22, M["graf"], 30); bpy.data.objects["in"].location = (0, .22, 0); plate("l", [(-.10, .10), (.10, .10), (.08, .04), (-.08, .04)], .19, .23, M["roz2"], r, bevel=.004)
def leviatan_cuib(M, r, s, x):
    if x: ars(M, r, oglinda([(-.34, .24), (.02, .30), (.06, .02), (-.34, -.08)], s)); return
    plate("g", oglinda([(-.60, .14), (-.10, .12), (-.10, -.10), (-.60, -.08)], s), -.08, .05, M["negru"], r, bevel=.02); body("b", [(-.48, .08, .08, 0), (-.24, .30, .22, 0), (.12, .34, .25, 0), (.42, .12, .10, 0)], M["graf"], r, n=22, m=32)
    for a, b, q in ((-.12, .08, .10), (.12, .08, .10), (0, -.16, .12)): ball("o", q, (a, b, .22), M["plasma"], r, (1, 1, .6))


# ---------- Gemenii (75): un ax mic și doi sori care se rotesc în jurul lui ----------
def gemenii(M, r, op):
    prindere(M, r, (.45, -.45), (.80, -.86), .07)
    for k in range(3): g = empty("g", r); g.rotation_euler = (0, 0, R(120 * k + 90)); plate("v", [(.34, -.20), (.88, -.10), (1.12, 0), (.88, .10), (.34, .20)], -.08, .14, M["carm"], g, bevel=.03, top=.88); plate("l", [(.50, -.03), (.90, -.015), (.90, .015), (.50, .03)], .135, .155, M["roz2"], g, bevel=.004)
    for k in range(3): g = empty("g", r); g.rotation_euler = (0, 0, R(120 * k + 30)); d = .12 * op; plate("sc", arc(.52 + d, .82 + d, -40, 40), -.12, .18, M["graf"], g, bevel=.035, top=.95); plate("sl", arc(.64 + d, .69 + d, -32, 32), .175, .195, M["roz"], g, bevel=.004)
    inelul(M, r, .38, .50, -.10, .20, M["aur"]); ball("miez", .30 + .08 * op, (0, 0, .10), M["plasma"], r, (1, 1, .7))
def soare(M, r, x):
    ball("s", .52, (0, 0, 0), M["plasma"], r); inelul(M, r, .62, .70, -.05, .08, M["aur"])
    for k in range(6): g = empty("g", r); g.rotation_euler = (0, 0, R(60 * k)); plate("r", [(.66, -.13), (.96, -.03), (.96, .03), (.66, .13)], -.07, .12, M["negru"] if k % 2 else M["carm"], g, bevel=.025, top=.86)
def pilon(M, r, s, x):
    if x: ars(M, r, oglinda([(-.20, .30), (.16, .30), (.12, .02), (-.10, .08)], s)); return
    plate("p", oglinda([(-.20, .46), (.14, .46), (.26, .10), (.14, -.40), (.0, -.70), (-.12, -.36), (-.22, .06)], s), -.08, .16, M["graf"], r, bevel=.04, top=.85); plate("c", oglinda([(-.10, .34), (.08, .34), (.14, .08), (.0, -.12), (-.12, .06)], s), .15, .22, M["carm"], r, bevel=.02, top=.88); ball("o", .10, (0, .10, .22), M["roz2"], r, (1, 1, .6)); plate("l", [(-.02, -.12), (.02, -.12), (.006, -.60), (-.006, -.60)], .15, .175, M["roz"], r, bevel=.003)


# ---------- Coroana Neagră (100) ----------
def neagra(M, r, op):
    P = arc(.86, 1.42, 180, 360, 26, 1, .62); plate("cerc", [(x, y + .30) for x, y in P], -.16, .20, M["graf"], r, bevel=.06, top=.96); plate("bord", [(x, y + .30) for x, y in arc(1.30, 1.38, 184, 356, 26, 1, .62)], .19, .25, M["carm"], r, bevel=.012); plate("bord", [(x, y + .30) for x, y in arc(.90, .97, 186, 354, 26, 1, .62)], .19, .24, M["carm"], r, bevel=.01)
    plate("frunte", [(-1.42, .34), (-1.10, .62), (0, .80), (1.10, .62), (1.42, .34), (.90, .20), (0, .30), (-.90, .20)], -.14, .22, M["graf"], r, bevel=.05, top=.93); plate("fl", [(-1.05, .46), (0, .62), (1.05, .46), (1.0, .42), (0, .57), (-1.0, .42)], .215, .25, M["carm"], r, bevel=.008)
    for k, (x, h) in enumerate([(-1.18, .72), (-.62, .98), (0, 1.24), (.62, .98), (1.18, .72)]):   # vârfurile coroanei, în sus
        y = .56 + .10 * (1 - abs(x)); plate("v", [(x - .20, y), (x - .05, y + h * .55), (x, y + h), (x + .05, y + h * .55), (x + .20, y)], -.08, .18, M["graf"], r, bevel=.03, top=.8); ball("g", .075, (x, y + h * .30, .16), M["roz2"], r, (1, 1.5, .7)); ball("p", .06, (x, y + h, .08), M["aur"], r)
    for k in range(6):   # irisul din mijloc se deschide
        g = empty("g", r, (0, .06, 0)); g.rotation_euler = (0, 0, R(60 * k)); d = .20 * op; plate("ir", [(.14 + d, -.05), (.52 + d * .5, -.26), (.60 + d * .4, 0), (.52 + d * .5, .26), (.14 + d, .05)], .06, .20, M["negru"], g, bevel=.02, top=.94); plate("il", [(.30 + d, -.02), (.50 + d * .5, -.02), (.50 + d * .5, .02), (.30 + d, .02)], .195, .215, M["roz"], g, bevel=.003)
    ball("miez", .44, (0, .06, 0), M["plasma"], r, (1, 1, .4))
    for s in (-1, 1): plate("br", oglinda([(1.30, .20), (1.94, .02), (1.90, -.22), (1.30, -.06)], s), -.10, .06, M["negru"], r, bevel=.03, top=.9)
def nestemata(M, r, x, k=1.0):
    if x: ars(M, r, [(-.24 * k, .26 * k), (.24 * k, .28 * k), (.16 * k, .02), (0, .08 * k), (-.16 * k, .0)]); return
    plate("m", [(-.30 * k, .34 * k), (.30 * k, .34 * k), (.36 * k, .04 * k), (0, -.66 * k), (-.36 * k, .04 * k)], -.08, .14, M["carm"], r, bevel=.03, top=.9); plate("n", [(-.23 * k, .26 * k), (.23 * k, .26 * k), (.27 * k, .04 * k), (0, -.50 * k), (-.27 * k, .04 * k)], .13, .17, M["negru"], r, bevel=.012, top=.95); plate("g", [(-.18 * k, .20 * k), (.18 * k, .20 * k), (.21 * k, .04 * k), (0, -.38 * k), (-.21 * k, .04 * k)], .16, .26, M["plasma"], r, bevel=.03, top=.55)
def neagra_aripa(M, r, s, x):
    if x: ars(M, r, oglinda([(-.40, .28), (.02, .34), (.10, .06), (-.40, -.10)], s)); return
    for k in range(3): plate("p", oglinda([(-.40, .34 - k * .16), (.30 - k * .06, .66 - k * .34), (.74 - k * .12, .50 - k * .44), (.62 - k * .12, .06 - k * .42), (.10, .06 - k * .20), (-.40, .02 - k * .06)], s), -.10 + k * .06, .03 + k * .07, M["graf"] if k != 1 else M["negru"], r, bevel=.025, top=.95); plate("l", oglinda([(-.10, .24 - k * .16), (.56 - k * .10, .42 - k * .40), (.55 - k * .10, .36 - k * .40), (-.10, .19 - k * .16)], s), .025 + k * .07, .045 + k * .07, M["carm"] if k != 1 else M["roz"], r, bevel=.004)
def spin(M, r, x):
    plate("a", [(0, .52), (.17, .10), (.10, -.10), (0, -.56), (-.10, -.10), (-.17, .10)], -.07, .12, M["graf"], r, bevel=.03, top=.75); ball("g", .12, (0, .02, .12), M["roz2"], r, (1, 1.3, .6)); inelul(M, r, .24, .31, -.03, .05, M["carm"], 40)


# familia: (corpul, lățime și înălțime în unități, centrul camerei), piese: nume → (funcție, l, h, centru)
F = {
    "straja": (None, {"bot": (straja_bot, 1.1, 1.0, (0, 0)), "lama": (straja_lama, 1.3, 1.3, (0, 0)), "umar_st": (lambda M, r, x: straja_umar(M, r, -1, x), 1.5, 1.6, (0, -.1)), "umar_dr": (lambda M, r, x: straja_umar(M, r, 1, x), 1.5, 1.6, (0, -.1))}),
    "matca": ((matca, 3.2, 2.9, (0, .16)), {"sac_st": (lambda M, r, x: matca_sac(M, r, -1, x), 1.1, 1.4, (0, 0)), "sac_dr": (lambda M, r, x: matca_sac(M, r, 1, x), 1.1, 1.4, (0, 0)), "ac": (matca_ac, 1.0, 1.4, (0, -.16)), "mina_st": (lambda M, r, x: matca_mina(M, r, -1, x), 1.4, 1.2, (0, 0)), "mina_dr": (lambda M, r, x: matca_mina(M, r, 1, x), 1.4, 1.2, (0, 0)), "falca_st": (lambda M, r, x: matca_falca(M, r, -1, x), .8, 1.2, (0, -.1)), "falca_dr": (lambda M, r, x: matca_falca(M, r, 1, x), .8, 1.2, (0, -.1))}),
    "secera": ((secera, 2.7, 3.1, (0, 0)), {"lama_st": (lambda M, r, x: secera_lama(M, r, -1, x), 1.9, 2.2, (0, -.3)), "lama_dr": (lambda M, r, x: secera_lama(M, r, 1, x), 1.9, 2.2, (0, -.3)), "ochi": (secera_ochi, 1.2, 1.2, (0, 0)), "mica_st": (lambda M, r, x: secera_mica(M, r, -1, x), .8, 1.4, (0, -.2)), "mica_dr": (lambda M, r, x: secera_mica(M, r, 1, x), .8, 1.4, (0, -.2)), "disc": (secera_disc, 1.4, 1.4, (0, 0))}),
    "furtuna": ((furtuna, 3.3, 2.7, (0, 0)), {"bob_st": (bobina, .8, 1.5, (0, -.1)), "bob_dr": (bobina, .8, 1.5, (0, -.1)), "glob": (glob, 1.2, 1.2, (0, 0)), "varf": (furtuna_varf, 1.1, 1.3, (0, -.1))}),
    "titan": ((titan, 4.6, 2.3, (0, .26)), {"turn": (lambda M, r, x: titan_turn(M, r, 1, x), 1.1, 1.7, (0, -.25)), "casa_st": (lambda M, r, x: titan_casa(M, r, -1, x), 1.1, 1.3, (0, 0)), "casa_dr": (lambda M, r, x: titan_casa(M, r, 1, x), 1.1, 1.3, (0, 0)), "poarta": (titan_poarta, 1.6, .9, (0, 0))}),
    "leviatan": ((leviatan, 3.7, 3.0, (0, .12)), {"inot_st": (lambda M, r, x: leviatan_inot(M, r, -1, x), 2.1, 1.5, (0, 0)), "inot_dr": (lambda M, r, x: leviatan_inot(M, r, 1, x), 2.1, 1.5, (0, 0)), "colt_st": (lambda M, r, x: leviatan_colt(M, r, -1, x), .8, 1.5, (0, -.2)), "colt_dr": (lambda M, r, x: leviatan_colt(M, r, 1, x), .8, 1.5, (0, -.2)), "cuib_st": (lambda M, r, x: leviatan_cuib(M, r, -1, x), 1.4, 1.1, (0, 0)), "cuib_dr": (lambda M, r, x: leviatan_cuib(M, r, 1, x), 1.4, 1.1, (0, 0))}),
    "gemenii": ((gemenii, 2.5, 2.5, (0, 0)), {"soare": (soare, 2.1, 2.1, (0, 0)), "pilon_st": (lambda M, r, x: pilon(M, r, -1, x), .7, 1.4, (0, -.1)), "pilon_dr": (lambda M, r, x: pilon(M, r, 1, x), .7, 1.4, (0, -.1))}),
    "neagra": ((neagra, 4.1, 3.1, (0, .72)), {"gem": (nestemata, .9, 1.2, (0, -.15)), "gem_mare": (lambda M, r, x: nestemata(M, r, x, 1.35), 1.2, 1.6, (0, -.2)), "aripa_st": (lambda M, r, x: neagra_aripa(M, r, -1, x), 1.7, 1.8, (.1, -.1)), "aripa_dr": (lambda M, r, x: neagra_aripa(M, r, 1, x), 1.7, 1.8, (0, -.1)), "spin": (spin, .8, 1.3, (0, 0))}),
}
INTREGI = ("disc", "glob", "soare", "spin", "lama", "ciob", "mosor", "lumina", "aschie", "zgura", "rotor", "ou", "bomba", "planeta", "icra", "peste", "mugur", "cocon", "ventuza", "inima", "celula", "container", "suflet", "sfera", "runa", "rest", "stea")   # piesele de pe orbită dispar cu totul când se rup
def randeaza(F, materiale):
    out, fam = sys.argv[1:3]; os.makedirs(out, exist_ok=True); C, P = F[fam]; L = [(f"corp.{k}", (lambda M, r, k=k: C[0](M, r, k / 7)), *C[1:]) for k in range(8)] if C else []
    for n, (f, w, h, look) in P.items(): L += [(n, (lambda M, r, f=f: f(M, r, False)), w, h, look)] + ([(n + "_x", (lambda M, r, f=f: f(M, r, True)), w, h, look)] if n not in INTREGI else [])
    for n, f, w, h, look in L:
        if len(sys.argv) > 3 and n not in sys.argv[3].split(","): continue
        reset(); studio(.95); f(materiale(fam), empty("r")); w, h = (int(math.ceil(q * PX * K / 2) * 2) for q in (w, h)); camera(w, h, look); bpy.context.scene.camera.data.ortho_scale = max(w, h) / (PX * K)
        c0, m = bake(shot()); np.savez_compressed(f"{out}/{n}.npz", c=c0, m=m, o=np.array([look[0] * PX * K, look[1] * PX * K])); print("gata", fam, n, flush=True)
if __name__ == "__main__": randeaza(F, lambda f: palet(*PAL[f]) if f in PAL else mats())
