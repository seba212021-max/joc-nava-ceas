"""Boșii lumii 2, Centura de Cristal: cristal tăiat, piatră și oglinzi, ținute în metal. Aceleași convenții ca în bosi.py.
bosi2.py <iesire> <familie> [cadre]"""
import sys
from bosi import *
from inamici import cristalin, piatra2, spin2

PAL2 = {   # carcasă, accent, umbră, lumini, plasmă; apoi cristalul: adânc, mijloc, vârf
    "fateta": ("#4a4f5e", "#c08a3a", "#14161d", "#ff3a5e", "#ffb0bc", ["#2c0008", "#d00a34", "#ff5a78", "#fff0f0"], ("#7a0a2c", "#ff2f66", "#ffe6ec")),
    "carabus": ("#574c46", "#8a3a1c", "#1a1512", "#ff7a1f", "#ffd09a", ["#331000", "#e04a00", "#ff9a3a", "#fff4dc"], ("#7a2400", "#ff7420", "#fff0d0")),
    "tesatoare": ("#3a3146", "#8f1f6a", "#120d18", "#ff40b0", "#ffc0e6", ["#26001c", "#c00c80", "#ff5cc0", "#fff0fa"], ("#5a0a4a", "#f0308f", "#ffe0f2")),
    "manta": ("#6a7080", "#b83a2e", "#191b22", "#ff5a48", "#ffc4b4", ["#300400", "#d82a18", "#ff7a60", "#fff2ea"], ("#701410", "#ff5040", "#ffe8e0")),
    "spargator": ("#7d8088", "#c4571c", "#17181c", "#ff7a24", "#ffd2a0", ["#331000", "#e85200", "#ffa040", "#fff6e0"], ("#7c1a30", "#ff4a6a", "#ffe8e8")),
    "candelabru": ("#b58238", "#d8a04a", "#1a120c", "#ff4a7a", "#ffd0d8", ["#30000c", "#d81048", "#ff6a90", "#fff2f4"], ("#800c38", "#ff4a80", "#fff0f2")),
    "idol": ("#5a5650", "#a8461e", "#15120f", "#ff5c1c", "#ffc890", ["#300c00", "#e03c00", "#ff8a38", "#fff6dc"], ("#7a1c0c", "#ff5a2c", "#ffeccc")),
    "inima": ("#231c28", "#9c1c44", "#0c090e", "#ff2a58", "#ffb4c4", ["#280008", "#cc0030", "#ff4a68", "#fff0f0"], ("#6a0428", "#ff1e54", "#ffdce4")),
}


def pal(f):
    p = PAL2[f]; M = palet(*p[:6]); M["cr"] = cristalin("crb", *p[6]); M["cr2"] = cristalin("crc", p[6][0], p[6][0], p[6][1]); M["st"] = piatra2(p[3]); M["crm"] = cristal_mare(*p[6])
    n = N("ogb"); x = n("ShaderNodeSeparateXYZ", {0: n("ShaderNodeTexCoord").outputs["Object"]}); t = n.math("FRACT", n.math("ADD", n.math("MULTIPLY", n.math("ABSOLUTE", x.outputs[0]), .8), n.math("MULTIPLY", x.outputs[1], 1.3)))
    c = n.ramp(t, [(0, lin("#6d7a92")), (.35, lin("#b9c4d6")), (.5, lin("#f4f7ff")), (.62, lin("#a2aec2")), (1, lin("#6d7a92"))]); q = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Metallic": .9, "Roughness": .12, "Coat Weight": .6, "Emission Color": c, "Emission Strength": .32}); n("ShaderNodeOutputMaterial", {0: q.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": 1.0}, aov_name="Metal"); M["og"] = n.m
    return M


def cristal_mare(adanc, mijloc, varf):
    """Pentru pietre mari: fiecare față are tonul ei, după direcția în care privește, cu vine fine înăuntru."""
    n = N("crm"); o = n("ShaderNodeTexCoord").outputs["Object"]; g = n("ShaderNodeNewGeometry"); s = n("ShaderNodeSeparateXYZ", {0: g.outputs["True Normal"]}).outputs; f = n("ShaderNodeTexNoise", {"Vector": o, "Scale": 1.8, "Detail": 3.0, "Distortion": 2.2}).outputs[0]
    ton = n.math("ADD", n.math("MULTIPLY", n.math("SINE", n.math("ADD", n.math("MULTIPLY", s[0], 7.0), n.math("MULTIPLY", s[1], 11.0))), .24), n.math("ADD", n.math("MULTIPLY", f, .42), .26)); c = n.ramp(ton, [(.16, lin(adanc)), (.50, lin(mijloc)), (.82, lin(varf))])
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .07, "Metallic": .3, "Coat Weight": 1.0, "Coat Roughness": .04, "Emission Color": c, "Emission Strength": .42}); n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .85}, aov_name="Metal"); return n.m
def gema(r, inele, m, n=8, at=(0, 0, 0), sy=1.0, rot=0.0):
    """Piatră tăiată: inele (rază, z, decalaj în jumătăți de pas), legate prin triunghiuri cu fețe plate."""
    V, F = [], []
    for q, z, d in inele: V += [(at[0] + q * math.cos(rot + (2 * k + d) * math.pi / n), at[1] + sy * q * math.sin(rot + (2 * k + d) * math.pi / n), at[2] + z) for k in range(n)]
    for i in range(len(inele) - 1):
        a, b, d = i * n, i * n + n, inele[i + 1][2] - inele[i][2]
        for k in range(n):
            j = (k + 1) % n
            if d == 0: F.append((a + k, a + j, b + j, b + k))
            elif d > 0: F += [(a + k, a + j, b + k), (a + j, b + j, b + k)]
            else: F += [(a + k, b + j, b + k), (a + k, a + j, b + j)]
    F += [tuple(range(n))[::-1], tuple(range(len(V) - n, len(V)))]; return add("gema", V, F, m, r, smooth=False)
def rotit(r, grade, at=(0, 0, 0)): g = empty("g", r, at); g.rotation_euler = (0, 0, R(grade)); return g
def fir(M, r, a, b, g, z, mat, z0=None):
    dx, dy = b[0] - a[0], b[1] - a[1]; l = math.hypot(dx, dy); nx, ny = -dy / l * g, dx / l * g
    return plate("fir", [(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - nx, a[1] - ny)], z - .03 if z0 is None else z0, z, mat, r, bevel=.006)
def bolovan(M, r, x, y, z, R0, sc, seed, mat=None):
    import random; q = random.Random(seed); o = ball("s", R0, (x, y, z), mat or M["st"], r, sc, seg=22)
    for v in o.data.vertices: v.co = v.co * q.uniform(.92, 1.07)
    return o


# ---------- Fateta: o piatră prețioasă uriașă în gheare de metal ----------
def fateta(M, r, op):
    prindere(M, r, (.55, -.80), (.80, -1.14))
    inelul(M, r, 1.02, 1.22, -.16, .10, M["graf"], 8); inelul(M, r, 1.08, 1.13, .095, .12, M["roz"], 8)
    gema(r, [(1.06, -.05, 0), (1.06, .12, 0), (.84, .34, 1), (.56, .46, 0)], M["crm"]); ball("miez", .40 + .06 * op, (0, 0, .34), M["plasma"], r, (1, 1, .5))
    for k in range(8):   # masa pietrei: opt pene care se dau în lături
        g = rotit(r, 45 * k + 22.5); d = .26 * op; plate("pana", [(.03 + d, 0), (.50 + d * .7, -.205), (.50 + d * .7, .205)], .44, .56, M["crm"], g, bevel=.015, top=.9)
    for k in range(8):
        g = rotit(r, 45 * k); plate("gh", [(.70 + .06 * op, -.045), (1.26, -.14), (1.34, 0), (1.26, .14), (.70 + .06 * op, .045)], .02, .40, M["carm"], g, bevel=.03, top=.72)
    for s in (-1, 1): plate("br", oglinda([(1.12, .24), (1.56, .18), (1.56, -.08), (1.12, -.14)], s), -.12, .06, M["negru"], r, bevel=.03, top=.9); plate("cor", oglinda([(.52, 1.00), (.86, 1.46), (.96, 1.36), (.86, .80)], s), -.08, .10, M["carm"], r, bevel=.03, top=.85); ball("cl", .07, (s * .88, 1.38, .06), M["roz2"], r)
def fateta_prisma(M, r, s, x):
    plate("g", oglinda([(-.52, .20), (-.05, .22), (-.05, -.06), (-.52, -.04)], s), -.10, .04, M["negru"], r, bevel=.02)
    if x: ars(M, r, oglinda([(-.26, .34), (.16, .40), (.24, .10), (.04, .0), (-.22, -.06)], s)); return
    spin2("k", (0, .60), (0, -.86), .27, M["cr"], r, .04); spin2("k", (s * .20, .40), (s * .34, -.42), .13, M["cr2"], r, .02)
    plate("c", oglinda([(-.36, .34), (.36, .40), (.42, .12), (-.36, .02)], s), -.12, .26, M["graf"], r, bevel=.045, top=.86); plate("a", oglinda([(-.24, .28), (.26, .32), (.28, .22), (-.24, .16)], s), .25, .30, M["carm"], r, bevel=.015); ball("v", .06, (0, .20, .30), M["roz2"], r, (1, 1, .7))
def fateta_lentila(M, r, x):
    if x: ars(M, r, [(-.26, .30), (.26, .32), (.18, .02), (-.02, .12), (-.20, .0)]); return
    plate("g", [(-.12, .52), (.12, .52), (.12, .20), (-.12, .20)], -.08, .10, M["negru"], r, bevel=.02); inelul(M, r, .30, .43, -.08, .18, M["graf"], 8); gema(r, [(.31, .0, 0), (.30, .16, 0), (.17, .28, 1)], M["cr"]); ball("i", .12, (0, -.02, .24), M["roz2"], r, (1, 1, .6))
    for a in (215, 270, 325): spin2("d", tuple(.40 * q for q in (math.cos(R(a)), math.sin(R(a)))), tuple(.74 * q for q in (math.cos(R(a)), math.sin(R(a)))), .085, M["cr2"], r, .04)
def aschie(M, r, x):
    spin2("a", (0, -.06), (0, .56), .15, M["cr"], r, .02); spin2("b", (0, .06), (0, -.60), .15, M["cr"], r, .02); inelul(M, r, .17, .25, -.05, .10, M["carm"], 6); ball("o", .07, (0, 0, .19), M["roz2"], r)
def fateta_foarfeca(M, r, s, x):
    plate("g", oglinda([(-.62, .14), (-.08, .12), (-.08, -.10), (-.62, -.06)], s), -.10, .03, M["negru"], r, bevel=.02)
    if x: ars(M, r, oglinda([(-.26, .30), (.06, .34), (.12, .06), (-.26, -.08)], s)); return
    plate("c", oglinda([(-.26, .40), (.16, .50), (.40, .20), (.34, -.20), (.0, -.30), (-.26, -.22)], s), -.12, .17, M["graf"], r, bevel=.05, top=.88); plate("l", oglinda([(-.06, -.10), (.20, -.10), (.30, -.44), (.10, -.98), (.02, -.50)], s), -.04, .14, M["cr"], r, bevel=.02, top=.7); plate("n", oglinda([(-.14, .28), (.12, .34), (.26, .14), (.20, -.04), (-.14, -.06)], s), .16, .22, M["carm"], r, bevel=.02, top=.9); ball("v", .08, (s * .06, .14, .24), M["roz2"], r, (1, 1, .6))


# ---------- Cărăbușul: gândac de piatră cu cristale sub elitre ----------
def carabus(M, r, op):
    prindere(M, r, (.40, -.84), (.72, -1.10))
    body("trup", [(-1.10, .22, .16, 0), (-.86, .56, .26, 0), (-.30, .98, .30, 0), (.34, 1.02, .30, 0), (.86, .66, .22, 0), (1.10, .20, .10, 0)], M["negru"], r, n=36, m=52, e=2.5)
    ball("miez", .46, (0, .12, .18), M["plasma"], r, (.62 + .3 * op, 1.35, .5))
    for k, (x, y, dx, dy, w) in enumerate([(0, .55, 0, .46, .13), (-.16, .24, -.12, .44, .11), (.16, .24, .12, .44, .11), (-.12, -.14, -.12, .38, .10), (.12, -.14, .12, .38, .10)]): spin2("k", (x, y - .1), (x + dx * (1 + op), y + dy), w * (1 + .25 * op), M["cr"], r, .32)
    for s in (-1, 1):   # elitrele: două coji de rocă ce se ridică
        g = empty("e", r, (s * (.10 + .10 * op), .84, 0)); g.rotation_euler = (0, 0, R(s * 15 * op)); E = [(.02, .10), (.42, .02), (.82, -.36), (.92, -.86), (.74, -1.36), (.36, -1.62), (.06, -1.40)]
        plate("el", oglinda(E, s), .18, .46, M["st"], g, bevel=.09, top=.82); plate("mu", oglinda([(.06, .02), (.12, .02), (.14, -1.30), (.08, -1.36)], s), .40, .50, M["carm"], g, bevel=.015)
        for k in range(3): plate("nerv", oglinda([(.26, -.18 - k * .36), (.72 - .02 * k, -.44 - k * .30), (.72 - .02 * k, -.52 - k * .30), (.26, -.28 - k * .36)], s), .44, .485, M["roz"] if k == 1 else M["graf"], g, bevel=.01)
        for k in range(3): a = R([34, 2, -28][k]); q = (s * (1.0 + .42 * math.cos(a)), .10 + .62 * math.sin(a)); fir(M, r, (s * .8, .1 + .3 * math.sin(a)), q, .055, .06, M["otel"], -.06); fir(M, r, q, (q[0] + s * .16, q[1] - .34), .035, .05, M["negru"], -.04)
    plate("cap", [(-.52, -.78), (.52, -.78), (.44, -1.12), (.18, -1.30), (-.18, -1.30), (-.44, -1.12)], -.02, .34, M["graf"], r, bevel=.05, top=.84); [ball("o", .085, (s * .28, -1.02, .32), M["roz2"], r, (1.2, 1, .6)) for s in (-1, 1)]
def carabus_cleste(M, r, s, x):
    plate("g", oglinda([(-.52, .34), (.0, .30), (.0, .06), (-.52, .12)], s), -.10, .05, M["negru"], r, bevel=.02)
    if x: ars(M, r, oglinda([(-.24, .42), (.18, .44), (.22, .12), (-.02, .04), (-.24, .06)], s)); return
    plate("c", oglinda([(-.30, .52), (.20, .60), (.46, .30), (.44, -.06), (.02, -.14), (-.32, .08)], s), -.12, .22, M["st"], r, bevel=.07, top=.84); plate("a", oglinda([(.10, -.02), (.44, .02), (.56, -.40), (.36, -.84), (.10, -1.00), (.26, -.56), (.24, -.28)], s), -.07, .16, M["carm"], r, bevel=.035, top=.88); plate("b", oglinda([(-.26, .04), (.0, -.04), (-.02, -.36), (.02, -.72), (-.20, -.50), (-.32, -.20)], s), -.07, .14, M["graf"], r, bevel=.03, top=.88)
    for a, b in (((.0, .30), (.26, .62)), ((-.10, .26), (-.06, .58))): spin2("k", (s * a[0], a[1]), (s * b[0], b[1]), .08, M["cr"], r, .20)
    plate("l", oglinda([(.40, -.30), (.45, -.36), (.32, -.76), (.29, -.72)], s), .15, .175, M["roz2"], r, bevel=.004)
def carabus_corn(M, r, x):
    if x: ars(M, r, [(-.28, .32), (.28, .34), (.20, .02), (.02, .12), (-.18, -.02)]); return
    plate("b", [(-.34, .40), (.34, .40), (.30, .02), (.14, -.12), (-.14, -.12), (-.30, .02)], -.12, .20, M["st"], r, bevel=.06, top=.85); spin2("k", (0, .16), (0, -.88), .19, M["cr"], r, .10); [spin2("k", (s * .16, .10), (s * .34, -.44), .09, M["cr2"], r, .06) for s in (-1, 1)]; plate("p", [(-.26, .30), (.26, .30), (.22, .18), (-.22, .18)], .19, .25, M["carm"], r, bevel=.015)
def carabus_ou(M, r, s, x):
    plate("g", oglinda([(-.60, .12), (0, .10), (0, -.08), (-.60, -.06)], s), -.09, .03, M["negru"], r, bevel=.02)
    if x: ars(M, r, oglinda([(-.34, .26), (.04, .30), (.10, .0), (-.34, -.10)], s)); return
    bolovan(M, r, 0, 0, 0, .40, (1, 1.12, .62), 7); inelul(M, r, .30, .37, .10, .24, M["carm"], 24); ball("o", .27, (0, 0, .14), M["plasma"], r, (1, 1, .55))
    for a in (50, 130, 230, 310): spin2("k", (.30 * math.cos(R(a)), .30 * math.sin(R(a))), (.60 * math.cos(R(a)), .60 * math.sin(R(a))), .07, M["cr"], r, .10)
def carabus_tep(M, r, s, x):
    if x: ars(M, r, oglinda([(-.18, .28), (.16, .30), (.12, .02), (-.06, .10)], s)); return
    plate("b", oglinda([(-.20, .40), (.20, .40), (.24, .08), (-.16, .04)], s), -.10, .18, M["graf"], r, bevel=.04, top=.88)
    for x0, y1, w in ((-.08, -.50, .10), (.10, -.70, .12)): spin2("k", (s * x0, .18), (s * (x0 + .05), y1), w, M["cr"], r, .08)


# ---------- Țesătoarea: un război de țesut rotund, cu fire de lumină ----------
def tesatoare(M, r, op):
    prindere(M, r, (.62, -.80), (.92, -1.14))
    inelul(M, r, .98, 1.20, -.12, .16, M["graf"], 12); inelul(M, r, .90, .97, -.02, .12, M["carm"], 72); inelul(M, r, 1.06, 1.10, .155, .18, M["roz"], 12)
    for k in range(24): a = R(15 * k); b = R(15 * k + 70 + 40 * op); fir(M, r, (.93 * math.cos(a), .93 * math.sin(a)), (.42 * math.cos(b), .42 * math.sin(b)), .013, .06 + .01 * (k % 2), M["roz2"] if k % 3 == 0 else M["roz"])
    for k in range(6):
        g = rotit(r, 60 * k + 30); plate("n", [(1.02, -.13), (1.30, -.09), (1.40, 0), (1.30, .09), (1.02, .13)], -.08, .24, M["carm"], g, bevel=.03, top=.85); ball("l", .05, (1.18, 0, .24), M["roz2"], g)
        g = rotit(r, 60 * k + 50 * op); d = .20 * op; plate("ir", [(.10 + d, -.02), (.46 + d * .4, -.25), (.54 + d * .3, .02), (.44 + d * .4, .22)], .12, .28, M["graf"] if k % 2 else M["negru"], g, bevel=.025, top=.9)
    ball("miez", .40, (0, 0, .06), M["plasma"], r, (1, 1, .6)); gema(r, [(.20, .16, 0), (.20, .30, 0), (.09, .44, 1)], M["cr"], 6)
    for s in (-1, 1):   # picioare lungi, îndoite în sus
        for a, k in ((62, 1.0), (38, .92)): p = (s * 1.05 * math.cos(R(a)), 1.05 * math.sin(R(a))); q = (s * (1.05 + .55 * k) * math.cos(R(a - 6)), (1.05 + .62 * k) * math.sin(R(a - 6))); fir(M, r, p, q, .05, .05, M["otel"], -.05); spin2("t", q, (q[0] + s * .20, q[1] - .52), .06, M["negru"], r, 0); ball("j", .075, (*q, .02), M["roz"], r)
        plate("br", oglinda([(1.10, .16), (1.62, .14), (1.62, -.10), (1.10, -.12)], s), -.10, .05, M["negru"], r, bevel=.03, top=.9)
def tesatoare_ac(M, r, s, x):
    if x: ars(M, r, [(-.24, .34), (.22, .38), (.18, .08), (.0, .16), (-.16, .04)]); return
    plate("c", [(-.26, .44), (.26, .44), (.30, .12), (.16, -.08), (-.16, -.08), (-.30, .12)], -.12, .18, M["graf"], r, bevel=.045, top=.86); inelul(M, r, .12, .20, .15, .26, M["carm"], 30); bpy.data.objects["in"].location = (0, .22, 0); ball("o", .10, (0, .22, .20), M["roz2"], r, (1, 1, .6))
    spin2("ac", (0, .02), (0, -1.02), .12, M["cr"], r, .06); [fir(M, r, (q * .20, .0), (q * .03, -.72), .012, .10, M["roz2"]) for q in (-1, 1)]
def tesatoare_fus(M, r, x):
    if x: ars(M, r, [(-.28, .30), (.28, .32), (.20, .02), (-.02, .10), (-.20, .0)]); return
    tube("f", [(-.70, .015), (-.46, .10), (-.30, .26), (.02, .30), (.20, .22), (.36, .10), (.50, .06)], M["negru"], r, (0, 0, .04), m=8)
    for k in range(5): y = .16 - k * .095; tube("s", [(y - .03, .27 - abs(k - 1.5) * .02), (y, .325 - abs(k - 1.5) * .02), (y + .03, .27 - abs(k - 1.5) * .02)], M["roz"] if k % 2 else M["carm"], r, (0, 0, .04), m=36, cap=False)
    ball("v", .08, (0, -.56, .06), M["roz2"], r)
def mosor(M, r, x):
    inelul(M, r, .34, .46, -.06, .10, M["graf"], 6); inelul(M, r, .24, .30, -.04, .14, M["roz"], 40); gema(r, [(.20, .0, 0), (.20, .14, 0), (.08, .28, 1)], M["cr"], 6)
    for k in range(3): g = rotit(r, 120 * k + 30); plate("d", [(.40, -.07), (.62, 0), (.40, .07)], -.04, .10, M["carm"], g, bevel=.015, top=.8)
def tesatoare_brat(M, r, s, x):
    plate("g", oglinda([(-.62, .16), (-.06, .22), (-.06, .0), (-.62, -.06)], s), -.09, .04, M["negru"], r, bevel=.02)
    if x: ars(M, r, oglinda([(-.24, .32), (.08, .34), (.10, .06), (-.24, -.04)], s)); return
    plate("a", oglinda([(-.22, .36), (.20, .58), (.52, .34), (.58, -.10), (.44, -.60), (.40, -.16), (.18, .04), (-.20, -.02)], s), -.08, .15, M["carm"], r, bevel=.04, top=.9); plate("l", oglinda([(.10, .38), (.38, .30), (.48, -.04), (.45, -.40), (.36, .0), (.08, .22)], s), .145, .17, M["roz"], r, bevel=.004); spin2("k", (s * .42, -.10), (s * .34, -.92), .10, M["cr"], r, .04)


# ---------- Manta: aripi de oglindă în jurul unui corp subțire ----------
def manta(M, r, op):
    prindere(M, r, (.36, -.72), (.74, -1.06))
    body("trup", [(-1.10, .10, .10, 0), (-.80, .34, .24, 0), (-.10, .50, .34, 0), (.50, .40, .28, 0), (1.05, .16, .12, 0), (1.55, .03, .03, 0)], M["graf"], r, n=36, m=40, e=2.3)
    for s in (-1, 1):
        for k in range(4):   # patru oglinzi suprapuse, ca niște pene; se desfac când încarcă
            g = empty("p", r, (s * .26, .42 - k * .30, 0)); g.rotation_euler = (0, 0, R(s * (18 - k * 16 + (10 - 7 * k) * op))); L = 1.12 - .09 * k
            plate("og", oglinda([(.0, .16), (L * .6, .22), (L, .06), (L * .8, -.14), (.0, -.12)], s), .02 + .035 * k, .13 + .035 * k, M["og"], g, bevel=.03, top=.94); plate("ra", oglinda([(.10, .20), (L * .6, .26), (L + .05, .07), (L, .05), (L * .6, .20), (.10, .15)], s), .02 + .035 * k, .16 + .035 * k, M["carm"], g, bevel=.012)
        plate("br", oglinda([(1.00, .12), (1.56, .10), (1.56, -.10), (1.00, -.16)], s), -.12, .0, M["negru"], r, bevel=.03, top=.9); fir(M, r, (s * .10, 1.10), (s * .34, 1.62), .035, .06, M["carm"], -.04); ball("oc", .075, (s * .24, -.78, .20), M["roz2"], r, (1, 1.4, .6))
    d = .13 * op; ball("miez", .30, (0, -.12, .24), M["plasma"], r, (1, 1.5, .5))
    for s in (-1, 1): plate("cl", oglinda([(.02 + d, .42), (.24 + d, .26), (.28 + d, -.24), (.14 + d, -.62), (.02 + d, -.70)], s), .30, .44, M["carm"], r, bevel=.03, top=.88)
    plate("cr", [(-.04, 1.20), (.04, 1.20), (.09, .44), (-.09, .44)], .16, .40, M["negru"], r, bevel=.02, top=.7)
def manta_aripa(M, r, s, x):
    plate("g", oglinda([(-.62, .22), (-.06, .22), (-.06, -.04), (-.62, .0)], s), -.10, .03, M["negru"], r, bevel=.02)
    if x: ars(M, r, oglinda([(-.30, .34), (.06, .40), (.14, .10), (-.06, .0), (-.30, .0)], s)); return
    P = [(-.30, .42), (.24, .66), (.66, .46), (.72, .0), (.52, -.56), (.22, -.86), (.12, -.36), (-.24, -.10)]; plate("ra", oglinda(P, s), -.07, .08, M["carm"], r, bevel=.03, top=.97); plate("og", oglinda([(-.18, .32), (.24, .54), (.56, .38), (.60, .0), (.44, -.46), (.24, -.64), (.22, -.28), (-.12, -.02)], s), .07, .15, M["og"], r, bevel=.03, top=.93)
    plate("cot", oglinda([(-.18, .20), (.16, .28), (.22, .06), (-.12, .0)], s), .14, .24, M["graf"], r, bevel=.03, top=.85); ball("v", .075, (s * .02, .14, .24), M["roz2"], r, (1, 1, .6))
def manta_ochi(M, r, x):
    if x: ars(M, r, [(-.24, .30), (.24, .32), (.16, .02), (-.02, .10), (-.18, .0)]); return
    plate("g", [(-.11, .50), (.11, .50), (.11, .16), (-.11, .16)], -.08, .08, M["negru"], r, bevel=.02); inelul(M, r, .27, .38, -.08, .16, M["og"], 40); ball("o", .27, (0, 0, .04), M["sticla"], r, (1, 1, .75)); ball("i", .15, (0, -.02, .19), M["plasma"], r, (1, 1, .5))
    for k in range(6): g = rotit(r, 60 * k + 30); plate("d", [(.34, -.09), (.52, 0), (.34, .09)], -.04, .10, M["carm"], g, bevel=.015, top=.8)
def manta_inot(M, r, s, x):
    if x: ars(M, r, oglinda([(-.18, .30), (.14, .30), (.12, .04), (-.08, .06)], s)); return
    plate("a", oglinda([(-.18, .40), (.18, .42), (.34, .02), (.24, -.44), (.0, -.80), (.04, -.34), (-.10, .0)], s), -.05, .10, M["og"], r, bevel=.03, top=.92); plate("m", oglinda([(.30, .02), (.37, .02), (.27, -.46), (.0, -.88), (.0, -.78), (.21, -.42)], s), -.04, .13, M["roz"], r, bevel=.006); plate("c", oglinda([(-.14, .38), (.16, .38), (.20, .14), (-.08, .10)], s), .09, .18, M["carm"], r, bevel=.02, top=.88)
def manta_disc(M, r, x):
    inelul(M, r, .30, .52, -.04, .08, M["og"], 8); inelul(M, r, .52, .57, -.05, .10, M["carm"], 8); ball("o", .17, (0, 0, .06), M["plasma"], r, (1, 1, .6))
    for k in range(4): g = rotit(r, 90 * k + 22.5); plate("s", [(.14, -.03), (.34, -.03), (.34, .03), (.14, .03)], -.02, .10, M["negru"], g, bevel=.01)


# ---------- Spărgătorul (125): navă grea cu burghiu, plină de cristale furate ----------
def spargator(M, r, op):
    plate("coca", [(-1.34, .54), (-1.0, 1.00), (1.0, 1.00), (1.34, .54), (1.22, -.32), (.70, -.78), (-.70, -.78), (-1.22, -.32)], -.22, .18, M["graf"], r, bevel=.08, top=.93)
    plate("prova", [(-.86, -.46), (.86, -.46), (.58, -.92), (-.58, -.92)], .02, .30, M["carm"], r, bevel=.05, top=.88)
    for k in range(5): plate("dunga", [(-.70 + k * .30, -.50), (-.58 + k * .30, -.50), (-.66 + k * .26, -.84), (-.76 + k * .26, -.84)], .285, .315, M["negru"], r, bevel=.006)
    plate("punte", [(-.98, .84), (.98, .84), (1.06, .40), (.86, -.26), (-.86, -.26), (-1.06, .40)], .16, .28, M["negru"], r, bevel=.04, top=.95)
    ball("foc", .40, (0, .20, .20), M["plasma"], r, (1.1, 1, .45)); inelul(M, r, .50, .60, .24, .38, M["aur"], 8); bpy.data.objects["in"].location = (0, .20, 0)
    for s in (-1, 1):   # ușile magaziei
        d = .34 * op; plate("usa", oglinda([(.01 + d, .56), (.34 + d, .52), (.48 + d, .20), (.34 + d, -.12), (.01 + d, -.16)], s), .34, .46, M["graf"], r, bevel=.03, top=.92); plate("ul", oglinda([(.10 + d, .24), (.34 + d, .24), (.34 + d, .16), (.10 + d, .16)], s), .455, .475, M["roz2"], r, bevel=.004)
        for x, y, a, b, w in ((.74, .60, .16, .34, .13), (.92, .40, .26, .22, .11), (.70, .28, .20, .20, .10), (.88, .04, .22, .06, .10)): spin2("cr", (s * x, y), (s * (x + a), y + b), w, M["cr"], r, .30)
        plate("tur", oglinda([(.40, .92), (.66, .92), (.66, 1.26), (.40, 1.26)], s), -.10, .24, M["negru"], r, bevel=.03, top=.9); plate("jar", oglinda([(.45, 1.14), (.61, 1.14), (.61, 1.22), (.45, 1.22)], s), .235, .255, M["roz2"], r, bevel=.003)
        plate("leg", oglinda([(1.22, .30), (2.1, .30), (2.1, .04), (1.18, -.06)], s), -.16, .02, M["negru"], r, bevel=.03, top=.92)
def burghiu(M, r, x):
    if x: ars(M, r, [(-.44, .34), (.44, .36), (.36, .04), (.10, .14), (-.12, .0), (-.38, .06)]); return
    tube("g", [(.44, .30), (.40, .44), (.18, .46), (.12, .40)], M["graf"], r, (0, 0, .04), m=12)
    for k in range(6): y = .12 - k * .16; q = .38 * (1 - k / 6.6); tube("s", [(y - .10, q * .66), (y - .02, q), (y + .03, q * .98), (y + .06, q * .80)], M["otel"] if k % 2 == 0 else M["carm"], r, (0, 0, .04), m=9)
    spin2("v", (0, -.66), (0, -1.02), .09, M["cr"], r, .04); inelul(M, r, .10, .16, .0, .02, M["roz"], 20)
def spargator_turn(M, r, s, x):
    if x: ars(M, r, [(-.34, .30), (.32, .34), (.34, .04), (.08, .12), (-.10, -.02), (-.34, .02)]); return
    tube("b", [(-.10, .42), (.10, .44), (.18, .36), (.20, .26)], M["graf"], r, axis="Z", m=10); plate("t", [(-.28, .30), (.28, .30), (.34, -.06), (.18, -.28), (-.18, -.28), (-.34, -.06)], .16, .34, M["carm"], r, bevel=.04, top=.86); tun(M, r, 0, -.14, .82, .16, .20); plate("l", [(-.14, .16), (.14, .16), (.14, .09), (-.14, .09)], .335, .355, M["roz2"], r, bevel=.004)
def rezervor(M, r, s, x):
    if x: ars(M, r, oglinda([(-.40, .32), (.04, .38), (.16, .10), (-.06, -.04), (-.40, -.08)], s)); return
    plate("c", oglinda([(-.44, .46), (.30, .52), (.46, .24), (.44, -.38), (.24, -.58), (-.40, -.48)], s), -.14, .10, M["graf"], r, bevel=.05, top=.93); inelul(M, r, .30, .42, .06, .22, M["carm"], 8); gema(r, [(.31, .06, 0), (.30, .20, 0), (.18, .36, 1)], M["cr"]); ball("o", .10, (0, 0, .32), M["roz2"], r, (1, 1, .5))
    for a in (45, 135, 225, 315): spin2("k", (.36 * math.cos(R(a)), .40 * math.sin(R(a))), (.62 * math.cos(R(a)), .68 * math.sin(R(a))), .07, M["cr2"], r, .10)


# ---------- Candelabrul (150): etaje de aramă și ciucuri de cristal ----------
def candelabru(M, r, op):
    prindere(M, r, (.24, -.70), (.44, -1.06), .06)
    for R0, z, n in ((1.24, .0, 12), (.84, .16, 10), (.46, .30, 8)):
        inelul(M, r, R0 - .09, R0 + .05, z - .08, z + .08, M["graf"], 72); inelul(M, r, R0 - .035, R0 - .005, z + .075, z + .10, M["roz"], 72)
        for k in range(n):
            g = rotit(r, 360 * k / n + (0 if n != 10 else 18)); spin2("p", (R0 - .02, 0), (R0 + .30 + .06 * op, 0), .075, M["cr"] if k % 2 else M["cr2"], g, z); tube("c", [(z + .06, .055), (z + .14, .075), (z + .18, .05)], M["carm"], g, (R0 - .02, 0, 0), axis="Z", m=14); ball("f", .038 + .02 * op, (R0 - .02, 0, z + .20), M["roz2"], g)
    for k in range(8): g = rotit(r, 45 * k); plate("sp", [(.22, -.028), (1.18, -.04), (1.18, .04), (.22, .028)], -.10, .07, M["carm"], g, bevel=.012, top=.9)
    gema(r, [(.34, .26, 0), (.34, .42, 0), (.20, .58, 1)], M["cr"], 8); ball("miez", .19 + .08 * op, (0, 0, .50), M["plasma"], r, (1, 1, .6))
    for s in (-1, 1): plate("br", oglinda([(1.20, .10), (1.72, .16), (1.72, -.04), (1.20, -.10)], s), -.10, .02, M["negru"], r, bevel=.03, top=.9)
def candelabru_brat(M, r, s, x):
    plate("g", oglinda([(-.54, .22), (.0, .34), (.0, .16), (-.54, .02)], s), -.08, .06, M["carm"], r, bevel=.03)
    if x: ars(M, r, oglinda([(-.18, .38), (.16, .40), (.16, .10), (-.14, .08)], s)); return
    tube("c", [(.10, .10), (.16, .30), (.24, .34), (.30, .20), (.42, .12)], M["graf"], r, (0, 0, .04), m=30); ball("f", .10, (0, .48, .06), M["roz2"], r, (1, 1.4, 1))
    for q, l, w in ((-.22, .52, .085), (0, .84, .12), (.22, .52, .085)): spin2("p", (q, .10), (q * 1.1, -l), w, M["cr"] if q == 0 else M["cr2"], r, .05)
def pandantiv(M, r, x):
    if x: ars(M, r, [(-.26, .34), (.26, .36), (.20, .06), (.0, .14), (-.20, .02)]); return
    tube("c", [(.18, .20), (.24, .36), (.34, .38), (.42, .22), (.56, .08)], M["graf"], r, (0, 0, .04), m=30); plate("a", [(-.30, .26), (.30, .26), (.38, -.06), (0, -.92), (-.38, -.06)], -.08, .16, M["cr"], r, bevel=.03, top=.62); plate("b", [(-.15, .12), (.15, .12), (.18, -.04), (0, -.46), (-.18, -.04)], .155, .21, M["plasma"], r, bevel=.01)
    for s in (-1, 1): spin2("p", (s * .34, .16), (s * .44, -.46), .08, M["cr2"], r, .02)
def lumina(M, r, x):
    inelul(M, r, .22, .32, -.06, .08, M["graf"], 36); ball("o", .20, (0, 0, .06), M["plasma"], r)
    for k in range(6): g = rotit(r, 60 * k); spin2("p", (.28, 0), (.62, 0), .075, M["cr"] if k % 2 else M["cr2"], g, .02)


# ---------- Idolul (175): mască de piatră cu ochi încinși ----------
def idol(M, r, op):
    prindere(M, r, (.66, -.76), (1.06, -1.00), .08)
    plate("fata", [(-1.06, .72), (-.66, 1.16), (.66, 1.16), (1.06, .72), (1.10, -.12), (.78, -.80), (.36, -1.04), (-.36, -1.04), (-.78, -.80), (-1.10, -.12)], -.20, .24, M["st"], r, bevel=.11, top=.90)
    plate("frunte", [(-.92, .70), (-.58, 1.02), (.58, 1.02), (.92, .70), (.62, .42), (.18, .30), (-.18, .30), (-.62, .42)], .22, .40, M["graf"], r, bevel=.05, top=.90)
    plate("nas", [(-.12, .36), (.12, .36), (.24, -.34), (.12, -.46), (-.12, -.46), (-.24, -.34)], .22, .50, M["st"], r, bevel=.05, top=.66); gema(r, [(.20, .38, 0), (.20, .46, 0), (.10, .60, 1)], M["cr"], 6, (0, .72, 0)); inelul(M, r, .20, .27, .36, .47, M["carm"], 6); bpy.data.objects["in"].location = (0, .72, 0)
    for s in (-1, 1):
        d = .10 * op; plate("orb", oglinda([(.22, .24 + d), (.80, .36 + d), (.92, .06), (.66, -.16 - d), (.28, -.10 - d)], s), .20, .29, M["negru"], r, bevel=.02); plate("och", oglinda([(.32, .14 + d), (.74, .23 + d), (.80, .06), (.62, -.08 - d), (.36, -.03 - d)], s), .285, .33, M["plasma"], r, bevel=.01)
        plate("spr", oglinda([(.20, .40 + d), (.94, .52 + d), (1.02, .36 + d), (.24, .24 + d)], s), .24, .46, M["carm"], r, bevel=.03, top=.9)
        plate("obr", oglinda([(.44, -.28), (.92, -.12), (.84, -.52), (.52, -.76)], s), .20, .32, M["graf"], r, bevel=.03, top=.86); plate("rana", oglinda([(.56, -.36), (.82, -.28), (.80, -.34), (.56, -.44)], s), .315, .335, M["roz"], r, bevel=.004)
        for k, (x, y, a, b, w) in enumerate([(.92, .70, .42, .52, .15), (.64, 1.02, .22, .50, .13), (1.02, .42, .44, .22, .11), (.26, 1.10, .06, .42, .12)]): spin2("cr", (s * x, y), (s * (x + a), y + b), w, M["cr"] if k % 2 == 0 else M["cr2"], r, .02)
        plate("br", oglinda([(1.02, .10), (1.70, .16), (1.70, -.10), (1.02, -.16)], s), -.16, .02, M["negru"], r, bevel=.03, top=.9)
def idol_mana(M, r, s, x):
    plate("g", oglinda([(-.80, .18), (-.20, .20), (-.20, -.06), (-.80, -.08)], s), -.12, .03, M["negru"], r, bevel=.02)
    if x: ars(M, r, oglinda([(-.36, .34), (.10, .42), (.18, .10), (-.06, .0), (-.36, -.06)], s), -.12, .12); return
    plate("p", oglinda([(-.38, .40), (.10, .54), (.44, .34), (.46, -.12), (.16, -.30), (-.34, -.20)], s), -.14, .20, M["st"], r, bevel=.08, top=.86)
    for k, (x0, l) in enumerate([(-.28, .56), (-.04, .72), (.20, .70), (.42, .50)]): plate("d", oglinda([(x0 - .10, -.10), (x0 + .10, -.10), (x0 + .11, -.10 - l * .62), (x0 - .07, -.10 - l * .62)], s), -.10, .16, M["st"], r, bevel=.045, top=.84); spin2("u", (s * (x0 + .02), -.06 - l * .56), (s * (x0 - .02), -.16 - l), .075, M["cr"], r, .03)
    inelul(M, r, .15, .23, .17, .27, M["carm"], 6); bpy.data.objects["in"].location = (s * .04, .12, 0); ball("o", .14, (s * .04, .12, .20), M["plasma"], r, (1, 1, .6))
def idol_falca(M, r, x):
    if x: ars(M, r, [(-.48, .28), (.48, .30), (.38, .02), (.10, .12), (-.12, .0), (-.40, .06)]); return
    plate("f", [(-.62, .34), (.62, .34), (.52, -.14), (.26, -.44), (-.26, -.44), (-.52, -.14)], -.14, .20, M["st"], r, bevel=.07, top=.88); plate("g", [(-.44, .22), (.44, .22), (.36, -.06), (-.36, -.06)], .18, .22, M["plasma"], r, bevel=.01)
    for k in range(5): x0 = -.36 + k * .18; plate("d", [(x0 - .065, .28), (x0 + .065, .28), (x0 + .03, .02), (x0 - .03, .02)], .20, .29, M["otel"], r, bevel=.015, top=.85)
    plate("b", [(-.40, -.16), (.40, -.16), (.22, -.36), (-.22, -.36)], .19, .26, M["carm"], r, bevel=.02)
def idol_cercel(M, r, s, x):
    if x: ars(M, r, oglinda([(-.16, .30), (.14, .30), (.10, .04), (-.08, .08)], s)); return
    plate("g", oglinda([(-.10, .52), (.10, .52), (.10, .20), (-.10, .20)], s), -.08, .06, M["negru"], r, bevel=.02); inelul(M, r, .20, .30, -.06, .14, M["carm"], 8); gema(r, [(.21, .02, 0), (.20, .12, 0), (.10, .26, 1)], M["cr"], 8); spin2("p", (0, -.20), (0, -.70), .10, M["cr2"], r, .02)


# ---------- Inima Centurii (200) ----------
def inima(M, r, op):
    H = [(0, -1.10), (-.34, -.80), (-.80, -.30), (-1.06, .18), (-1.04, .60), (-.76, .88), (-.40, .90), (-.12, .70), (0, .50)]; H = H + [(-x, y) for x, y in reversed(H[1:-1])]
    k = 1 + .03 * op; plate("coaja", [(x * 1.12, y * 1.10) for x, y in H], -.24, .06, M["graf"], r, bevel=.07, top=.97); plate("adanc", [(x * .98, y * .98) for x, y in H], .04, .14, glow("auriu", "#ffa850", 1.9), r, bevel=.03); prindere(M, r, (.52, -.62), (.98, -1.12), .07)
    # inima e făcută din cioburi care se depărtează când bate
    P = [[(0, .50), (-.12, .70), (-.40, .90), (-.44, .30)], [(-.40, .90), (-.76, .88), (-1.04, .60), (-.44, .30)], [(-1.04, .60), (-1.06, .18), (-.80, -.30), (-.44, .30)], [(-.80, -.30), (-.34, -.80), (-.22, -.20), (-.44, .30)], [(0, .50), (-.44, .30), (-.22, -.20), (0, -.06)], [(-.22, -.20), (-.34, -.80), (0, -1.10), (0, -.06)]]
    for s in (-1, 1):
        for i, q in enumerate(P):
            cx = sum(p[0] for p in q) / 4; cy = sum(p[1] for p in q) / 4 + .05; d = .035 + .13 * op; l = math.hypot(cx, cy); ox, oy = cx / l * d, cy / l * d; t = .90; Q = [((cx + (x - cx) * t + ox) * -s * k, (cy - .05 + (y - cy + .05) * t + oy) * k) for x, y in q]
            plate("ciob", Q, .10, .34 + .07 * ((i * 3) % 4) / 2, M["crm"], r, bevel=.02, top=.58).data.polygons.foreach_set("use_smooth", [False] * 6)
        for a, b, g in (((.40, .92), (.62, 1.48), .11), ((.14, .74), (.18, 1.40), .13)): plate("vas", oglinda([(a[0] - g, a[1]), (b[0] - g, b[1]), (b[0] + g, b[1] + .04), (a[0] + g, a[1])], s), -.14, .16, M["graf"], r, bevel=.05, top=.8); plate("vl", oglinda([(a[0] - .02, a[1] + .04), (b[0] - .02, b[1] - .06), (b[0] + .02, b[1] - .06), (a[0] + .02, a[1] + .04)], s), .15, .175, M["roz2"], r, bevel=.004)
        plate("br", oglinda([(1.00, .16), (1.74, .10), (1.74, -.12), (.98, -.10)], s), -.18, .0, M["negru"], r, bevel=.03, top=.9)
        for y, a in ((.42, 14), (-.02, -12)): g = empty("c", r, (s * 1.02, y, 0)); g.rotation_euler = (0, 0, R(s * a)); plate("cs", oglinda([(-.12, .11), (.30, .05), (.34, -.05), (-.12, -.11)], s), -.05, .22, M["carm"], g, bevel=.03, top=.85)
def inima_valva(M, r, s, x):
    if x: ars(M, r, oglinda([(-.24, .32), (.18, .34), (.18, .04), (-.02, .10), (-.20, .0)], s)); return
    tube("v", [(-.10, .36), (.10, .38), (.18, .30), (.20, .20)], M["graf"], r, axis="Z", m=8)
    for k in range(3): g = rotit(r, 120 * k + 90); plate("p", [(.04, 0), (.22, -.15), (.32, 0), (.22, .15)], .16, .28, M["cr"], g, bevel=.02, top=.7)
    ball("o", .11, (0, 0, .20), M["roz2"], r, (1, 1, .7)); spin2("k", (0, -.28), (0, -.72), .10, M["cr2"], r, .04)
def inima_varf(M, r, x):
    if x: ars(M, r, [(-.32, .32), (.32, .34), (.24, .02), (.0, .12), (-.22, .0)]); return
    plate("m", [(-.40, .42), (.40, .42), (.44, .08), (.16, -.20), (-.16, -.20), (-.44, .08)], -.12, .16, M["graf"], r, bevel=.05, top=.88); spin2("k", (0, .20), (0, -.98), .22, M["cr"], r, .12); [spin2("k", (s * .22, .14), (s * .32, -.56), .11, M["cr2"], r, .08) for s in (-1, 1)]; plate("a", [(-.28, .32), (.28, .32), (.24, .18), (-.24, .18)], .20, .30, M["carm"], r, bevel=.02)
def artera(M, r, s, x):
    plate("g", oglinda([(-.80, .16), (-.20, .16), (-.20, -.06), (-.80, -.06)], s), -.12, .03, M["negru"], r, bevel=.02)
    if x: ars(M, r, oglinda([(-.36, .30), (.06, .36), (.14, .06), (-.36, -.10)], s), -.12, .12); return
    plate("a", oglinda([(-.38, .34), (.10, .56), (.50, .44), (.62, .04), (.50, -.44), (.28, -.70), (.26, -.26), (.02, -.06), (-.38, -.14)], s), -.12, .16, M["graf"], r, bevel=.06, top=.88); plate("v", oglinda([(-.26, .20), (.12, .38), (.40, .30), (.48, .02), (.40, -.34), (.34, -.12), (.10, .12), (-.26, .04)], s), .15, .18, M["plasma"], r, bevel=.006)
    for a, b, w in (((.30, .40), (.52, .86), .10), ((.52, .16), (.92, .30), .09), ((.36, -.34), (.30, -1.02), .12)): spin2("k", (s * a[0], a[1]), (s * b[0], b[1]), w, M["cr"], r, .04)


def d2(f, *q, **k): return {"st": (lambda M, r, x: f(M, r, -1, x), *q), "dr": (lambda M, r, x: f(M, r, 1, x), *q)}
def per(n, f, w, h, look=(0, 0)): return {f"{n}_{s}": v for s, v in d2(f, w, h, look).items()}
F2 = {
    "fateta": ((fateta, 3.2, 3.0, (0, .16)), {**per("prisma", fateta_prisma, 1.2, 1.7, (0, -.1)), "lentila": (fateta_lentila, 1.4, 1.6, (0, -.12)), "ciob": (aschie, .7, 1.3, (0, 0)), **per("foarfeca", fateta_foarfeca, 1.4, 1.6, (0, -.2))}),
    "carabus": ((carabus, 3.4, 2.7, (0, -.05)), {**per("cleste", carabus_cleste, 1.3, 1.8, (0, -.18)), "corn": (carabus_corn, 1.0, 1.5, (0, -.2)), **per("ou", carabus_ou, 1.4, 1.3), **per("tep", carabus_tep, .8, 1.3, (0, -.12))}),
    "tesatoare": ((tesatoare, 3.8, 3.6, (0, .34)), {**per("ac", tesatoare_ac, .8, 1.7, (0, -.25)), "fus": (tesatoare_fus, .9, 1.4, (0, -.1)), "mosor": (mosor, 1.3, 1.3, (0, 0)), **per("brat", tesatoare_brat, 1.4, 1.7, (0, -.15))}),
    "manta": ((manta, 3.4, 3.0, (0, .28)), {**per("aripa", manta_aripa, 1.6, 1.8, (0, -.1)), "ochi": (manta_ochi, 1.2, 1.2, (0, 0)), **per("inot", manta_inot, .9, 1.5, (0, -.2)), "disc": (manta_disc, 1.3, 1.3, (0, 0))}),
    "spargator": ((spargator, 4.4, 2.5, (0, .16)), {"burghiu": (burghiu, 1.1, 1.7, (0, -.26)), **per("turn", spargator_turn, 1.0, 1.7, (0, -.25)), **per("rezervor", rezervor, 1.4, 1.5, (0, 0))}),
    "candelabru": ((candelabru, 3.7, 3.4, (0, 0)), {**per("brat", candelabru_brat, 1.2, 1.7, (0, -.1)), "pandantiv": (pandantiv, 1.1, 1.7, (0, -.15)), "lumina": (lumina, 1.4, 1.4, (0, 0))}),
    "idol": ((idol, 3.6, 3.0, (0, .22)), {**per("mana", idol_mana, 1.8, 1.6, (0, -.15)), "falca": (idol_falca, 1.4, .9, (0, 0)), **per("cercel", idol_cercel, .8, 1.4, (0, -.1))}),
    "inima": ((inima, 3.6, 2.9, (0, .18)), {**per("valva", inima_valva, .9, 1.4, (0, -.15)), "varf": (inima_varf, 1.0, 1.6, (0, -.26)), **per("artera", artera, 1.9, 2.1, (0, -.05)), "aschie": (aschie, .7, 1.3, (0, 0))}),
}
if __name__ == "__main__": randeaza(F2, pal)
