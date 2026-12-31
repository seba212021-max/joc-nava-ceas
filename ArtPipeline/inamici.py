"""Inamicii lumii 1, bossul Straja, decorul orbital, monedele și bonusurile. Inamicii privesc în jos, spre navă."""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *


def mats():
    M = {}
    M["graf"] = hull("graf", "#4a5160", metal=0.75, rough=0.30, panel=0.16, wear=0.55, line=0.55)
    M["carm"] = hull("carm", "#b3182f", metal=0.4, rough=0.24, panel=0.18, wear=0.28, line=0.5, seed=0.05)
    M["negru"] = hull("negru", "#15181f", metal=0.7, rough=0.36, panel=0.12, wear=0.5, line=0.5, seed=0.11)
    M["fier"] = hull("fier", "#98a2b8", metal=0.62, rough=0.30, panel=0.16, wear=0.45, line=0.55, seed=0.21)
    M["otel"] = plain("otel2", "#8f97a8", 1.0, 0.28)
    M["aur"] = plain("aur2", "#c98a35", 1.0, 0.25)
    M["roz"] = glow("roz", "#ff2f6e", 2.3); M["roz2"] = glow("roz2", "#ff9dbb", 3.0)
    n = N("plasma"); o = n("ShaderNodeTexCoord").outputs["Object"]; ns = n("ShaderNodeTexNoise", {"Vector": o, "Scale": 5.5, "Detail": 5.0, "Distortion": 1.6}).outputs[0]
    fa = n("ShaderNodeLayerWeight", {0: 0.35}).outputs["Facing"]; q = n.math("SUBTRACT", n.math("MULTIPLY", ns, 1.9), n.math("MULTIPLY", fa, 0.75))
    c = n.ramp(q, [(0.18, (.10, .0, .03, 1)), (0.45, (.85, .02, .12, 1)), (0.68, (1.0, .22, .34, 1)), (0.92, (1, .86, .84, 1))]); e = n("ShaderNodeEmission", {0: c, 1: 1.5}); n("ShaderNodeOutputMaterial", {0: e.outputs[0]}); M["plasma"] = n.m
    M["sticla"] = plain("sticla2", "#1a0610", 0.2, 0.05, 1.0)
    return M


def roi(M, r):
    """Dronă mică: ochi central, două lame curbate."""
    body("b", [(-.30, .05, .05, 0), (-.20, .15, .14, .02), (.02, .19, .18, .02), (.22, .12, .12, 0), (.36, .03, .03, 0)], M["graf"], r, n=22, m=28)
    ball("ochi", .105, (0, -.17, .10), M["sticla"], r); ball("iris", .062, (0, -.215, .145), M["roz2"], r)
    for s in (-1, 1):
        plate("lama", [(s * .12, .10), (s * .30, .27), (s * .56, .22), (s * .68, -.02), (s * .60, -.36), (s * .565, -.44), (s * .53, -.10), (s * .40, .02), (s * .22, -.06)], -.035, .055, M["carm"], r, bevel=.022, top=.95)
        plate("lum", [(s * .50, .12), (s * .565, .06), (s * .575, -.14), (s * .545, -.13), (s * .54, .03)], .055, .072, M["roz"], r, bevel=.004)
        tube("ax", [(.08, .055), (.34, .045)], M["otel"], r, (0, .06, .0), axis="X", m=16) if s > 0 else tube("ax", [(-.34, .045), (-.08, .055)], M["otel"], r, (0, .06, .0), axis="X", m=16)
        tube("mot", [(.18, .055), (.36, .07), (.40, .055), (.385, .02)], M["negru"], r, (s * .10, 0, .02), m=18)


def tunar(M, r):
    """Platformă grea, cu un tun mare și două casete."""
    plate("corp", [(-.30, .42), (.30, .42), (.46, .16), (.40, -.20), (.18, -.36), (-.18, -.36), (-.40, -.20), (-.46, .16)], -.13, .13, M["graf"], r, bevel=.05, top=.88)
    plate("pl", [(-.20, .36), (.20, .36), (.27, .12), (.18, -.10), (-.18, -.10), (-.27, .12)], .13, .20, M["carm"], r, bevel=.03, top=.90)
    tube("tun", [(.10, .13), (-.18, .13), (-.24, .105), (-.56, .095), (-.58, .125), (-.68, .125), (-.70, .10), (-.70, .07), (-.62, .06)], M["negru"], r, (0, 0, .12), m=30)
    tube("inel", [(-.28, .112), (-.30, .118), (-.34, .118), (-.36, .110)], M["aur"], r, (0, 0, .12)); tube("gura", [(-.63, .062), (-.635, .01)], M["roz2"], r, (0, 0, .12))
    for s in (-1, 1):
        body("cas", [(-.34, .04, .05, 0), (-.28, .12, .12, 0), (.18, .13, .13, 0), (.34, .06, .07, 0)], M["carm"], r, n=16, m=24, e=3.2).location = (s * .56, .02, 0)
        plate("brat", [(s * .34, .12), (s * .52, .10), (s * .52, -.06), (s * .34, -.10)], -.05, .06, M["otel"], r, bevel=.02)
        for k in range(3): plate("lum", [(s * .50, .12 - k * .11), (s * .62, .12 - k * .11), (s * .62, .075 - k * .11), (s * .50, .075 - k * .11)], .115, .137, M["roz"], r, bevel=.004)
        tube("mot", [(.30, .07), (.46, .09), (.50, .07), (.48, .02)], M["negru"], r, (s * .22, 0, 0), m=20)


def kamikaze(M, r):
    """Suliță: corp lung, vârf încins, trei aripioare."""
    body("b", [(-.80, .012, .012, 0), (-.62, .05, .05, 0), (-.30, .10, .10, .01), (.10, .13, .13, .01), (.40, .10, .10, 0), (.52, .05, .05, 0)], M["graf"], r, n=30, m=26)
    body("varf", [(-.84, .008, .008, .0), (-.70, .045, .046, .0), (-.58, .058, .060, .0), (-.52, .03, .03, .0)], M["roz2"], r, n=14, m=18)
    for s in (-1, 1):
        plate("a", [(s * .09, .02), (s * .20, .10), (s * .46, .52), (s * .43, .60), (s * .30, .50), (s * .10, .42)], -.025, .035, M["carm"], r, bevel=.016, top=.95)
        plate("a2", [(s * .07, -.34), (s * .19, -.14), (s * .17, -.06), (s * .08, -.10)], -.02, .03, M["otel"], r, bevel=.01)
        plate("l", [(s * .24, .24), (s * .27, .24), (s * .40, .50), (s * .37, .50)], .035, .05, M["roz"], r, bevel=.003)
    plate("cr", [(-.018, -.10), (.018, -.10), (.022, .46), (-.022, .46)], .05, .26, M["carm"], r, bevel=.012, top=.86)
    tube("mot", [(.40, .085), (.54, .10), (.58, .08), (.55, .02)], M["negru"], r, m=22)


def scutier(M, r):
    """Semilună blindată în față, corp mic în spate."""
    P = []; n = 13
    for k in range(n): a = math.radians(-158 + 136 * k / (n - 1)); P.append((.80 * math.cos(a), .16 + .66 * math.sin(a)))
    for k in range(n): a = math.radians(-26 - 128 * k / (n - 1)); P.append((.60 * math.cos(a), .20 + .44 * math.sin(a)))
    plate("sem", P, -.10, .15, M["graf"], r, bevel=.045, top=.95)
    for k in range(5):
        a0, a1 = (math.radians(-150 + 24.6 * k + 2.2), math.radians(-150 + 24.6 * (k + 1) - 2.2)); q = [(.76 * math.cos(a), .16 + .62 * math.sin(a)) for a in (a0, (a0 + a1) / 2, a1)] + [(.64 * math.cos(a), .17 + .50 * math.sin(a)) for a in (a1, (a0 + a1) / 2, a0)]
        plate("pl", q, .13, .20, M["carm"], r, bevel=.02, top=.93)
    Q = [(.615 * math.cos(math.radians(-150 + 120 * k / 10)), .185 + .47 * math.sin(math.radians(-150 + 120 * k / 10))) for k in range(11)] + [(.585 * math.cos(math.radians(-30 - 120 * k / 10)), .19 + .44 * math.sin(math.radians(-30 - 120 * k / 10))) for k in range(11)]
    plate("lum", Q, .14, .165, M["roz"], r, bevel=.003)
    body("b", [(-.22, .06, .06, .02), (-.10, .17, .16, .03), (.18, .22, .20, .03), (.42, .14, .13, .02), (.50, .05, .05, .02)], M["negru"], r, n=22, m=28, e=2.6)
    ball("och", .10, (0, .06, .17), M["sticla"], r); ball("ir", .055, (0, .03, .235), M["roz2"], r)
    for s in (-1, 1):
        plate("br", [(s * .16, .22), (s * .58, .10), (s * .60, -.02), (s * .16, .04)], -.03, .06, M["otel"], r, bevel=.02); tube("mot", [(.36, .06), (.50, .075), (.54, .06), (.52, .02)], M["negru"], r, (s * .12, 0, .02), m=18)


def mina(M, r, u=0):
    """Mină: sferă blindată cu opt coarne și un brâu care clipește."""
    ball("c", .34, (0, 0, 0), M["negru"], r); tube("br", [(-.06, .335), (-.05, .37), (.05, .37), (.06, .335)], M["carm"], r, axis="Z", m=40); ball("lum", .15, (0, 0, .27), M["roz2"], r, (1, 1, .6)); tube("in", [(.24, .23), (.30, .24), (.31, .19), (.26, .17)], M["otel"], r, axis="Z", m=36, cap=False)
    for k in range(8):
        g = empty("g", r); g.rotation_euler = (0, 0, math.radians(45 * k)); tube("cn", [(.30, .085), (.42, .07), (.44, .045), (.60, .012)], M["otel"] if k % 2 else M["carm"], g, axis="X", m=16)
        if k % 2: ball("vf", .035, (.60, 0, 0), M["roz"], g)


def reparator(M, r):
    """Reparator: cadru deschis, cu patru brațe subțiri și un emițător în mijloc."""
    for k in range(4):
        g = empty("g", r); g.rotation_euler = (0, 0, math.radians(90 * k + 45)); plate("b", [(.16, -.06), (.50, -.045), (.62, .02), (.50, .06), (.16, .06)], -.05, .06, M["graf"], g, bevel=.02, top=.9); tube("m", [(-.07, .12), (.06, .14), (.10, .10), (.11, .03)], M["carm"], g, (.60, 0, 0), axis="Z", m=26); ball("l", .055, (.60, 0, .10), M["roz2"], g, (1, 1, .6))
    tube("c", [(-.10, .22), (.06, .25), (.13, .20), (.15, .12)], M["negru"], r, axis="Z", m=36)
    for a in (0, 90): g = empty("g", r); g.rotation_euler = (0, 0, math.radians(a)); plate("x", [(-.17, -.05), (.17, -.05), (.17, .05), (-.17, .05)], .14, .185, M["roz2"], g, bevel=.01)


def teleportat(M, r):
    """Teleportat: un ac de cristal prins între două semiluni desfăcute."""
    plate("ac", [(0, .54), (.13, .12), (.09, -.10), (0, -.60), (-.09, -.10), (-.13, .12)], -.07, .13, M["roz"], r, bevel=.03, top=.7); plate("ac2", [(0, .30), (.05, .08), (0, -.30), (-.05, .08)], .12, .16, M["roz2"], r, bevel=.01)
    for s in (-1, 1):
        L = [math.radians(-62 + 124 * k / 10) for k in range(11)]; plate("sl", [(s * (.10 + .46 * math.cos(a)), .50 * math.sin(a)) for a in L] + [(s * (.13 + .27 * math.cos(a)), .44 * math.sin(a)) for a in reversed(L)], -.06, .08, M["negru"], r, bevel=.025, top=.93)
        plate("sv", [(s * .30, .40), (s * .46, .66), (s * .42, .34)], -.03, .07, M["carm"], r, bevel=.015); plate("sj", [(s * .30, -.40), (s * .46, -.70), (s * .42, -.34)], -.03, .07, M["carm"], r, bevel=.015); plate("l", [(s * .44, .16), (s * .485, .10), (s * .485, -.10), (s * .44, -.16)], .075, .095, M["roz"], r, bevel=.004)


def divizor(M, r):
    """Divizor: două jumătăți blindate, ținute împreună de o cusătură aprinsă."""
    for s in (-1, 1):
        body("j", [(-.44, .06, .06, 0), (-.28, .20, .18, 0), (.08, .25, .22, 0), (.34, .16, .14, 0), (.44, .05, .05, 0)], M["graf"], r, n=22, m=30).location = (s * .27, 0, 0)
        plate("p", [(s * .16, .26), (s * .42, .20), (s * .46, -.06), (s * .34, -.24), (s * .18, -.16)], .13, .24, M["carm"], r, bevel=.03, top=.85); plate("a", [(s * .46, .16), (s * .72, .34), (s * .66, .02), (s * .48, -.08)], -.04, .06, M["otel"], r, bevel=.02); ball("o", .06, (s * .27, -.26, .14), M["roz2"], r); tube("m", [(.36, .07), (.48, .09), (.52, .07), (.50, .02)], M["negru"], r, (s * .27, 0, 0), m=18)
    for k in range(4): y = .24 - k * .17; plate("c", [(-.09, y + .035), (.09, y + .035), (.09, y - .035), (-.09, y - .035)], .04, .19, M["roz2"] if k % 2 else M["roz"], r, bevel=.01)


# ---------- lumea 2: Centura de Cristal ----------
def cristalin(nume="cr2", adanc="#6d0c34", mijloc="#ff3f7d", varf="#ffe3ea"):
    """Cristal cald, al inamicilor: culorile reci rămân ale navei și ale cristalelor neutre."""
    n = N(nume); o = n("ShaderNodeTexCoord").outputs["Object"]; f = n("ShaderNodeTexNoise", {"Vector": o, "Scale": 4.5, "Detail": 4.0, "Distortion": 1.3}).outputs[0]; fa = n("ShaderNodeLayerWeight", {0: .4}).outputs["Facing"]
    c = n.ramp(n.math("ADD", n.math("MULTIPLY", f, .9), n.math("MULTIPLY", fa, .35)), [(.25, lin(adanc)), (.58, lin(mijloc)), (.95, lin(varf))])
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .12, "Metallic": .25, "Coat Weight": .8, "Coat Roughness": .08, "Emission Color": c, "Emission Strength": .55}); n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .75}, aov_name="Metal"); return n.m
def piatra2(jar="#ff3b6a"):
    n = N("st2"); o = n("ShaderNodeTexCoord").outputs["Object"]; a = n("ShaderNodeTexNoise", {"Vector": o, "Scale": 3.2, "Detail": 8.0, "Roughness": .62}).outputs[0]; v = n("ShaderNodeTexVoronoi", {"Vector": o, "Scale": 2.6}, feature="DISTANCE_TO_EDGE").outputs[0]
    c = n.ramp(a, [(.3, lin("#2f2c33")), (.55, lin("#6e6770")), (.8, lin("#a79d9d"))]); g = n.ramp(v, [(0, 1.0), (.045, 0.0)]); b = n("ShaderNodeBump", {"Height": a, "Strength": .8, "Distance": .12}).outputs[0]
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .78, "Metallic": .1, "Normal": b, "Emission Color": lin(jar), "Emission Strength": n.math("MULTIPLY", g, 2.2)}); n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .15}, aov_name="Metal"); return n.m
def spin2(nume, a, b, w, m, r, z=.02):
    """Prismă ascuțită, de la baza `a` la vârful `b`."""
    dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy); ux, uy = dx / L, dy / L; V = []
    for t, k in ((0, .75), (.62, 1.0)): V += [(a[0] + dx * t - uy * w * k * math.cos(q), a[1] + dy * t + ux * w * k * math.cos(q), z + w * k * math.sin(q)) for q in [2 * math.pi * i / 6 + .3 for i in range(6)]]
    V.append((b[0], b[1], z)); F = [tuple(range(5, -1, -1))] + [(i, (i + 1) % 6, 6 + (i + 1) % 6, 6 + i) for i in range(6)] + [(6 + i, 6 + (i + 1) % 6, 12) for i in range(6)]; return add(nume, V, F, m, r, smooth=False)


def oglinda(M, r, sus=False):
    """Oglindă: corp îngust și două plăci lustruite. Strânse pe spate cât e vulnerabil, unite în față cât reflectă."""
    n = N("og"); x = n("ShaderNodeSeparateXYZ", {0: n("ShaderNodeTexCoord").outputs["Object"]}); t = n.math("FRACT", n.math("ADD", n.math("MULTIPLY", x.outputs[0], 1.7), n.math("MULTIPLY", x.outputs[1], 2.3)))   # dungi de lumină, ca pe o sticlă lustruită
    c = n.ramp(t, [(0, lin("#7f8ea8")), (.35, lin("#c9d4e6")), (.5, lin("#ffffff")), (.62, lin("#b4c0d4")), (1, lin("#7f8ea8"))]); q = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Metallic": .9, "Roughness": .12, "Coat Weight": .6, "Emission Color": c, "Emission Strength": .5}); n("ShaderNodeOutputMaterial", {0: q.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": 1.0}, aov_name="Metal"); m = n.m
    body("b", [(-.34, .05, .05, 0), (-.20, .14, .13, .02), (.10, .17, .16, .02), (.36, .10, .10, 0), (.46, .04, .04, 0)], M["graf"], r, n=22, m=26); ball("o", .085, (0, -.10, .13), M["roz2"], r)
    for s in (-1, 1):
        tube("mot", [(.30, .06), (.44, .075), (.48, .06), (.46, .02)], M["negru"], r, (s * .13, 0, 0), m=16)
        if sus:
            plate("pl", [(s * .015, -.60), (s * .36, -.44), (s * .74, -.10), (s * .70, .10), (s * .38, -.16), (s * .015, -.30)], .02, .13, m, r, bevel=.03, top=.93); plate("ra", [(s * .015, -.64), (s * .38, -.48), (s * .78, -.10), (s * .74, -.10), (s * .36, -.44), (s * .015, -.60)], .02, .15, M["roz"], r, bevel=.006); plate("br", [(s * .10, .10), (s * .46, .02), (s * .44, -.10), (s * .10, -.04)], -.04, .04, M["otel"], r, bevel=.015)
        else:
            plate("pl", [(s * .20, .30), (s * .34, .52), (s * .66, .62), (s * .70, .50), (s * .46, .20), (s * .26, -.02)], -.02, .08, m, r, bevel=.025, top=.92); plate("ra", [(s * .34, .55), (s * .66, .66), (s * .66, .62), (s * .34, .52)], -.01, .09, M["carm"], r, bevel=.006); plate("br", [(s * .10, .16), (s * .32, .18), (s * .30, .06), (s * .10, .04)], -.04, .04, M["otel"], r, bevel=.015); plate("um", [(s * .12, .02), (s * .34, -.06), (s * .28, -.26), (s * .14, -.18)], -.03, .08, M["carm"], r, bevel=.02)


def geoda(M, r, piatra=False):
    """Rockling: gândac cu spatele de cristale; la început stă închis într-un bolovan crăpat."""
    if piatra:
        import random; z = random.Random(4); m = piatra2()
        for x, y, q, R0 in ((0, 0, 0, .52), (-.30, .16, .04, .30), (.32, .12, .02, .32), (.10, -.30, .05, .30), (-.24, -.24, .02, .27), (.06, .34, 0, .28)): o = ball("s", R0, (x, y, q), m, r, (1, .92, .6), seg=20); [setattr(v, "co", v.co * z.uniform(.90, 1.09)) for v in o.data.vertices]
        for a, b in (((-.16, .30), (-.34, .66)), ((.26, .28), (.44, .58)), ((.34, -.14), (.66, -.22))): spin2("k", a, b, .075, cristalin(), r, .12)
        return
    body("b", [(-.40, .06, .05, 0), (-.26, .20, .15, 0), (.06, .30, .20, 0), (.30, .20, .15, 0), (.42, .05, .05, 0)], M["graf"], r, n=24, m=30); m = cristalin()
    for a, b, w in (((0, .02), (0, .74), .11), ((-.12, .02), (-.36, .60), .085), ((.12, .02), (.36, .60), .085), ((-.18, -.06), (-.60, .26), .065), ((.18, -.06), (.60, .26), .065)): spin2("k", a, b, w, m, r, .16)
    for s in (-1, 1):
        plate("g", [(s * .10, -.30), (s * .30, -.28), (s * .36, -.50), (s * .20, -.68), (s * .24, -.48), (s * .14, -.42)], -.02, .10, M["carm"], r, bevel=.02, top=.92); ball("o", .055, (s * .10, -.26, .16), M["roz2"], r); plate("p", [(s * .24, -.06), (s * .54, -.20), (s * .50, -.30), (s * .24, -.18)], -.05, .02, M["otel"], r, bevel=.012)


def prisma(M, r):
    """Prism: o prismă triunghiulară într-o ramă de metal, cu lumina adunată în vârful de jos."""
    T = lambda k, y=0: [(0, -.62 * k + y), (.54 * k, .34 * k + y), (-.54 * k, .34 * k + y)]
    plate("r", [(-.12, -.62), (.12, -.62), (.68, .32), (.58, .48), (-.58, .48), (-.68, .32)], -.10, .06, M["graf"], r, bevel=.04, top=.94); plate("s", T(.86, .02), .02, .24, cristalin("cr3", "#7a1238", "#ff5a86", "#fff0ee"), r, bevel=.02, top=.42)
    for a in (0, 120, 240): g = empty("g", r); g.rotation_euler = (0, 0, math.radians(a)); plate("c", [(-.10, .40), (.10, .40), (.14, .56), (-.14, .56)], -.06, .16, M["carm"], g, bevel=.025, top=.9)
    ball("v", .07, (0, -.60, .10), M["roz2"], r)
    for s in (-1, 1): tube("m", [(.40, .07), (.56, .09), (.60, .07), (.58, .02)], M["negru"], r, (s * .28, 0, 0), m=18)


def legat(M, r):
    """Linker: bobină rotundă cu două coarne între care sare raza."""
    tube("i", [(-.09, .40), (-.07, .48), (.07, .48), (.10, .40), (.07, .31), (-.07, .31)], M["graf"], r, axis="Z", m=48); tube("l", [(.075, .43), (.10, .425), (.10, .375), (.075, .37)], M["roz"], r, axis="Z", m=48); ball("c", .20, (0, 0, .02), M["plasma"], r, (1, 1, .8))
    for k in range(3): g = empty("g", r); g.rotation_euler = (0, 0, math.radians(120 * k + 90)); plate("sp", [(.16, -.035), (.36, -.05), (.36, .05), (.16, .035)], -.03, .06, M["otel"], g, bevel=.012)
    for s in (-1, 1): plate("co", [(s * .40, .20), (s * .60, .16), (s * .74, -.06), (s * .70, -.22), (s * .62, -.06), (s * .46, .0)], -.05, .10, M["carm"], r, bevel=.025, top=.92); ball("v", .06, (s * .71, -.21, .03), M["roz2"], r)
    plate("cr", [(-.10, .40), (.10, .40), (.05, .70), (-.05, .70)], -.04, .09, M["carm"], r, bevel=.02, top=.85)


def boss_corp(M, r, op):
    """Miezul Strajei: carcasă cu șase petale care descoperă un miez de plasmă."""
    tube("baza", [(-.16, .80), (-.10, .92), (.04, .94), (.12, .84), (.15, .66), (.10, .56)], M["graf"], r, axis="Z", m=72)
    tube("jgheab", [(.05, .58), (.02, .50), (-.05, .44)], M["negru"], r, axis="Z", m=60, cap=False)
    tube("inel", [(.135, .775), (.155, .770), (.155, .752), (.14, .745)], M["roz"], r, axis="Z", m=72, cap=False)
    for k in range(12):
        a = math.radians(30 * k + 15); g = empty("g", r); g.rotation_euler = (0, 0, a)
        plate("nit", [(.80, -.12), (.915, -.10), (.915, .10), (.80, .12)], .05, .135, M["carm"] if k % 3 else M["otel"], g, bevel=.018, top=.94)
    ball("miez", .36, (0, 0, .02), M["plasma"], r, (1, 1, .55)); tube("grila", [(.225, .37), (.25, .35), (.25, .32), (.225, .30)], M["aur"], r, axis="Z", m=60, cap=False)
    for k in range(6):
        a = math.radians(60 * k); g = empty("p", r); g.rotation_euler = (0, 0, a); h = empty("h", g, (.56 + .02 * op, 0, .17)); h.rotation_euler = (0, math.radians(58 * op), 0)
        w = math.tan(math.radians(29.3))
        plate("petala", [(-.50, -.012), (-.02, -.54 * w * .98), (.05, -.50 * w), (.05, .50 * w), (-.02, .54 * w * .98), (-.50, .012)], .0, .085, M["graf"], h, bevel=.022, top=.95)
        plate("pet2", [(-.36, -.06), (-.06, -.20), (-.02, 0), (-.06, .20), (-.36, .06)], .08, .115, M["carm"], h, bevel=.014, top=.92)
        plate("pl", [(-.30, -.012), (-.08, -.012), (-.08, .012), (-.30, .012)], .112, .125, M["roz"], h, bevel=.003)
    # pinteni jos, spre jucător
    for s in (-1, 1):
        plate("pint", [(s * .30, -.78), (s * .52, -.66), (s * .50, -.98), (s * .40, -1.20), (s * .35, -1.02)], -.06, .09, M["carm"], r, bevel=.03, top=.9)
        plate("umar", [(s * .74, .30), (s * 1.10, .20), (s * 1.14, -.16), (s * .80, -.26)], -.08, .10, M["negru"], r, bevel=.03, top=.92)
        plate("ul", [(s * .92, .12), (s * 1.02, .10), (s * 1.03, -.06), (s * .93, -.08)], .10, .118, M["roz"], r, bevel=.004)


def boss_brat(M, r, s, rupt=False):
    """Brațul-tun; `rupt` lasă ciotul ars. Grinda dinspre corp rămâne în ambele stări, deci ruperea nu mută nimic."""
    plate("gr", [(-.88 * s, .20), (-.30 * s, .26), (-.30 * s, -.02), (-.88 * s, .02)], -.10, .03, M["graf"], r, bevel=.03, top=.92); plate("grl", [(-.80 * s, .125), (-.40 * s, .135), (-.40 * s, .095), (-.80 * s, .095)], .028, .045, M["roz"], r, bevel=.004)
    tube("piston", [(-.24, .045), (.24, .045)], M["otel"], r, (-.58 * s, -.05, .02), axis="X", m=20)
    if rupt:
        plate("c", [(-.34 * s, .30), (-.02 * s, .34), (.10 * s, .10), (-.06 * s, -.02), (.02 * s, -.14), (-.34 * s, -.10)], -.10, .12, M["negru"], r, bevel=.03, top=.8); plate("j", [(-.10 * s, .16), (.03 * s, .12), (-.05 * s, .02)], .10, .13, M["roz2"], r, bevel=.004); return
    plate("c", [(-.34 * s, .36), (.10 * s, .62), (.32 * s, .46), (.36 * s, -.10), (.22 * s, -.44), (-.16 * s, -.44), (-.34 * s, -.12)], -.13, .15, M["graf"], r, bevel=.05, top=.90)
    plate("p", [(-.20 * s, .30), (.08 * s, .48), (.22 * s, .38), (.25 * s, .02), (-.20 * s, -.04)], .14, .22, M["carm"], r, bevel=.03, top=.9)
    for q in (-1, 1): tube("t", [(-.10, .10), (-.46, .10), (-.50, .08), (-.86, .072), (-.88, .095), (-1.0, .095), (-1.01, .06), (-.94, .05)], M["negru"], r, (q * .115 + .03 * s, .1, .10), m=24)
    plate("l", [(.02 * s, .28), (.10 * s, .30), (.10 * s, .08), (.02 * s, .06)], .215, .235, M["roz"], r, bevel=.004); tube("in", [(-.50, .235), (-.52, .245), (-.57, .245), (-.59, .235)], M["aur"], r, (.03 * s, .1, .02), m=40)


def satelit(r):
    alb = hull("sa", "#aeb6c4", metal=.5, rough=.3, panel=.16, wear=.3); pan = hull("sp", "#0c1f4d", metal=.7, rough=.18, panel=.20, wear=.05, line=.9); a = plain("sau", "#c98a35", 1, .3)
    body("b", [(-.5, .08, .08, 0), (-.42, .20, .20, 0), (.30, .22, .22, 0), (.42, .10, .10, 0)], alb, r, e=3.5); tube("ant", [(.42, .05), (.62, .04), (.66, .28), (.74, .36), (.70, .30)], a, r)
    for s in (-1, 1):
        tube("br", [(.2 * s, .03), (.5 * s, .03)] if s > 0 else [(-.5, .03), (-.2, .03)], a, r, axis="X", m=12)
        for k in range(3): plate("p", [(s * (.48 + k * .44), .26), (s * (.88 + k * .44), .26), (s * (.88 + k * .44), -.26), (s * (.48 + k * .44), -.26)], -.012, .016, pan, r, bevel=.008)


def statie(r):
    """Arc de stație orbitală: inel cu module, văzut de sus; trece lent prin fundal."""
    alb = hull("st", "#9aa5b8", metal=.55, rough=.3, panel=.24, wear=.3); neg = hull("sn", "#252b36", metal=.8, rough=.35, panel=.14, wear=.5); lum = glow("sl", "#ffd9a0", 2.2); alba = glow("sb", "#6fd8ff", 2.4)
    R = 4.3
    for k in range(-9, 10):
        a = math.radians(4.4 * k); g = empty("g", r, (0, -R, 0)); g.rotation_euler = (0, 0, a)
        plate("m", [(-.155, R - .26), (.155, R - .26), (.165, R + .26), (-.165, R + .26)], -.16, .16 + .05 * (k % 3 == 0), alb if k % 2 else neg, g, bevel=.035, top=.92)
        plate("t", [(-.05, R - .46), (.05, R - .46), (.05, R - .24), (-.05, R - .24)], -.05, .05, neg, g, bevel=.01)
        if k % 2: plate("f", [(-.09, R + .10), (.09, R + .10), (.09, R + .145), (-.09, R + .145)], .155, .175, lum, g, bevel=.003)
        elif k % 3 == 0: plate("f", [(-.02, R - .15), (.02, R - .15), (.02, R + .15), (-.02, R + .15)], .20, .225, alba, g, bevel=.003)
    plate("grinda", [(-.10, .0), (.10, .0), (.10, -2.4), (-.10, -2.4)], -.07, .07, neg, r, bevel=.02)
    for k in range(6): plate("gx", [(-.22, -.55 - k * .3), (.22, -.55 - k * .3), (.22, -.62 - k * .3), (-.22, -.62 - k * .3)], -.04, .10, alb, r, bevel=.01)


def piatra(nume, a, b, sc):
    """Rocă: două tonuri, cratere și praf; relieful vine din aceeași hartă."""
    n = N(nume); o = n("ShaderNodeTexCoord").outputs["Object"]; f = n("ShaderNodeTexNoise", {"Vector": o, "Scale": 2.2 * sc, "Detail": 9.0, "Roughness": .62}).outputs[0]
    v = n("ShaderNodeTexVoronoi", {"Vector": o, "Scale": 2.6 * sc}).outputs[0]; v2 = n("ShaderNodeTexVoronoi", {"Vector": o, "Scale": 6.5 * sc}).outputs[0]
    cr = n.math("ADD", n.ramp(v, [(.0, .0), (.22, .25), (.30, 1.0), (.42, .72)]), n.math("MULTIPLY", n.ramp(v2, [(.0, .0), (.24, .4), (.32, 1.0), (.44, .75)]), .45)); h = n.math("ADD", n.math("MULTIPLY", f, .8), n.math("MULTIPLY", cr, .5))
    c = n.mix(n.ramp(f, [(.38, 0.0), (.62, 1.0)]), lin(a), lin(b)); c = n.mix(n.math("MULTIPLY", n.ramp(cr, [(.4, 1.0), (.95, 0.0)]), .45), c, (0.01, .01, .014, 1)); bp = n("ShaderNodeBump", {"Height": h, "Strength": .9, "Distance": .10}).outputs[0]
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .92, "Normal": bp}); n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .02}, aov_name="Metal"); return n.m


def luna(r): ball("l", 1.72, (0, 0, 0), piatra("lu", "#8d929e", "#c9ccd2", .55), r, seg=96)


def asteroid(r, k):
    import random; from mathutils import noise; q = random.Random(20 + k); o = ball("a", .62, (0, 0, 0), piatra("as", ["#4d4650", "#5c5048", "#3f4552", "#574a56"][k % 4], ["#8a7f86", "#97836f", "#79808f", "#94808c"][k % 4], 1.3), r, seg=72); d = Vector((q.uniform(0, 9), q.uniform(0, 9), k * 3.1))
    for v in o.data.vertices: u = v.co.normalized(); v.co = u * .62 * (1 + .55 * noise.noise(u * 1.3 + d) + .18 * noise.noise(u * 3.4 + d))
    o.scale = (q.uniform(.9, 1.25), q.uniform(.7, 1.0), .85); o.rotation_euler = (0, 0, q.uniform(0, 3))


def santier(r):
    """Șantier orbital: o carenă pe jumătate construită, prinsă între două schele cu reflectoare."""
    alb = hull("st", "#8f9aad", metal=.6, rough=.32, panel=.20, wear=.35); neg = hull("sn", "#232936", metal=.8, rough=.36, panel=.14, wear=.5); lum = glow("sl", "#ffd9a0", 2.4); alba = glow("sb", "#6fd8ff", 2.2)
    body("nava", [(-1.9, .10, .08, 0), (-1.3, .42, .26, 0), (-.2, .56, .32, 0), (.7, .52, .30, 0)], alb, r, n=30, m=40, e=2.6)
    for k in range(5): y = .85 + k * .26; tube("c", [(-.03, .46 - k * .05), (-.03, .50 - k * .05), (.03, .50 - k * .05), (.03, .46 - k * .05)], neg, r, (0, y, 0), m=36, cap=False)
    for k in (-1, 0, 1): plate("lj", [(k * .34 - .03, .6), (k * .34 + .03, .6), (k * .22 + .03, 1.95), (k * .22 - .03, 1.95)], .0, .06, neg, r, bevel=.01)
    for s in (-1, 1):
        plate("sc", [(s * .86, -2.0), (s * 1.02, -2.0), (s * 1.02, 2.1), (s * .86, 2.1)], -.10, .12, neg, r, bevel=.02)
        for k in range(7):
            y = -1.7 + k * .6; plate("br", [(s * .50, y - .04), (s * .88, y - .06), (s * .88, y + .06), (s * .50, y + .04)], .02, .10, alb if k % 2 else neg, r, bevel=.01); plate("l", [(s * .90, y - .05), (s * .98, y - .05), (s * .98, y + .05), (s * .90, y + .05)], .12, .14, lum if k % 3 else alba, r, bevel=.003)
        plate("mac", [(s * 1.02, .3), (s * 1.62, .22), (s * 1.62, .10), (s * 1.02, .06)], -.04, .06, alb, r, bevel=.015); plate("cab", [(s * 1.5, .30), (s * 1.74, .30), (s * 1.74, .0), (s * 1.5, .0)], -.08, .10, neg, r, bevel=.02)


def epava(r):
    """Bucată ruptă dintr-o stație: trei module de inel, grinzi îndoite și cabluri."""
    alb = hull("st", "#7f8796", metal=.55, rough=.4, panel=.22, wear=.6); neg = hull("sn", "#1d212a", metal=.8, rough=.4, panel=.14, wear=.6); lum = glow("sl", "#ff9a4a", 1.6); R0 = 2.6
    for k in range(-3, 3):
        a = math.radians(9 * k + 2 * math.sin(k * 7)); g = empty("g", r, (0, -R0, 0)); g.rotation_euler = (0, 0, a); d = .05 * math.sin(k * 5)
        plate("m", [(-.19, R0 - .30 + d), (.19, R0 - .30), (.20, R0 + .30 - d), (-.20, R0 + .26)] if k not in (-3, 2) else [(-.19, R0 - .30), (.10, R0 - .24), (.02, R0), (.16, R0 + .20), (-.20, R0 + .28)], -.17, .17, alb if k % 2 else neg, g, bevel=.035, top=.92)
        if k in (-1, 1): plate("f", [(-.10, R0 + .06), (.10, R0 + .06), (.10, R0 + .11), (-.10, R0 + .11)], .165, .185, lum, g, bevel=.003)
    for k, (x, y, a, l) in enumerate([(-.5, -.3, 1.2, .9), (.1, -.5, 1.9, 1.1), (.6, -.35, 1.6, .7), (1.05, .1, .3, .5), (-1.15, .15, 2.8, .6)]):
        dx, dy = math.cos(a) * l * (1 if k > 2 else -1), math.sin(a) * l * (1 if k > 2 else -1); nx, ny = -dy / l * .035, dx / l * .035; plate("gr", [(x + nx, y + ny), (x + dx + nx, y + dy + ny), (x + dx - nx, y + dy - ny), (x - nx, y - ny)], -.05, .03, neg, r, bevel=.01)


def ciob(M, r, k):
    import random; q = random.Random(k); n = q.randint(4, 6); P = [(math.cos(2 * math.pi * i / n) * q.uniform(.10, .26), math.sin(2 * math.pi * i / n) * q.uniform(.06, .22)) for i in range(n)]
    plate("c", P, -.03, .04, M[["graf", "carm", "graf", "otel"][k % 4]], r, bevel=.012, top=.9)


def moneda(r):
    a = plain("mon", "#ffb52e", 1, .2); b = plain("mon2", "#ff9a1a", 1, .28)
    tube("m", [(-.05, .27), (-.06, .30), (-.045, .32), (.045, .32), (.06, .30), (.05, .27), (.035, .25)], a, r, axis="Z", m=48); tube("f", [(-.03, .26), (.03, .26)], b, r, axis="Z", m=48)
    S = [(.19 * (1 if i % 2 == 0 else .42) * math.sin(math.pi * i / 4), .19 * (1 if i % 2 == 0 else .42) * math.cos(math.pi * i / 4)) for i in range(8)]
    plate("s", S, .03, .065, a, r, bevel=.01, top=.85)


def capsula(r, fel):
    col = {"rapid": "#ffe14a", "dubla": "#5dffb0", "scut": "#58b8ff", "magnet": "#d98bff"}[fel]; m = plain("met", "#7d8798", 1, .25); g = glow("g", col, 4); gl = plain("st", "#070c16", .3, .06, 1)
    hexa = lambda R, o=0: [(R * math.cos(math.radians(60 * k + 30 + o)), R * math.sin(math.radians(60 * k + 30 + o))) for k in range(6)]
    plate("h", hexa(.62), -.10, .06, m, r, bevel=.04, top=.95); plate("i", hexa(.50), .05, .085, gl, r, bevel=.02); tube("r", [(.07, .56), (.095, .545), (.095, .52), (.07, .505)], g, r, axis="Z", m=6, cap=False).rotation_euler = (0, 0, math.radians(30))
    if fel == "rapid":
        for y in (-.17, .06): plate("s", [(-.22, y - .06), (0, y + .13), (.22, y - .06), (.22, y - .16), (0, y + .03), (-.22, y - .16)], .08, .12, g, r, bevel=.006)
    elif fel == "dubla":
        for x in (-.13, .13): plate("s", [(x - .055, -.24), (x + .055, -.24), (x + .055, .12), (x, .26), (x - .055, .12)], .08, .12, g, r, bevel=.006)
    elif fel == "scut": plate("s", [(0, .26), (.22, .17), (.20, -.06), (0, -.27), (-.20, -.06), (-.22, .17)], .08, .12, g, r, bevel=.01)
    else:
        A = [(.24 * math.cos(math.radians(a)), -.02 + .24 * math.sin(math.radians(a))) for a in range(180, 361, 20)] + [(.24, .22), (.11, .22)] + [(.11 * math.cos(math.radians(a)), -.02 + .11 * math.sin(math.radians(a))) for a in range(360, 179, -20)] + [(-.11, .22), (-.24, .22)]
        plate("s", A, .08, .12, g, r, bevel=.004)


# ---------- lumea 3: Forja Solară ----------
def carbune(jar=1.0, sc=3.0, varf="#ffc2cc", tare=3.2):
    """Cărbune: negru, cu crăpături roz-albe, ca să nu se piardă în decorul portocaliu."""
    n = N("cb"); o = n("ShaderNodeTexCoord").outputs["Object"]; a = n("ShaderNodeTexNoise", {"Vector": o, "Scale": 3.6, "Detail": 8.0, "Roughness": .62}).outputs[0]; v = n("ShaderNodeTexVoronoi", {"Vector": o, "Scale": sc}, feature="DISTANCE_TO_EDGE").outputs[0]
    g = n.math("MULTIPLY", n.ramp(v, [(0, 1.0), (.07 if sc > 2 else .035, 0.0)]), jar); c = n.ramp(a, [(.3, lin("#2c2a35")), (.55, lin("#6b6472")), (.8, lin("#a89fa8"))]); b = n("ShaderNodeBump", {"Height": n.math("SUBTRACT", a, g), "Strength": .9, "Distance": .12}).outputs[0]
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .7, "Metallic": .15, "Normal": b, "Emission Color": n.mix(g, lin("#ff1f5a"), lin(varf)), "Emission Strength": n.math("MULTIPLY", g, tare)}); n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .15}, aov_name="Metal"); return n.m


def cenusa(M, r):
    """Cinder: mortier zburător, cu două guri late îndreptate în sus și un coș de jar."""
    body("b", [(-.40, .06, .06, 0), (-.26, .17, .15, .01), (.04, .23, .20, .02), (.30, .17, .15, .01), (.42, .06, .06, 0)], M["fier"], r, n=24, m=32, e=2.6)
    plate("bot", [(0, -.52), (.13, -.34), (.15, -.12), (0, -.04), (-.15, -.12), (-.13, -.34)], .10, .22, M["carm"], r, bevel=.03, top=.86); ball("o", .062, (0, -.30, .22), M["roz2"], r, (1, 1, .6)); tube("jar", [(-.10, .13), (.02, .15), (.08, .12), (.05, .09)], M["negru"], r, (0, .16, .14), axis="Z", m=32); ball("jb", .10, (0, .16, .19), M["plasma"], r, (1, 1, .55))
    for s in (-1, 1):
        plate("umar", [(s * .16, .20), (s * .36, .22), (s * .40, -.06), (s * .18, -.10)], -.06, .10, M["otel"], r, bevel=.025)
        tube("tun", [(-.26, .10), (-.24, .16), (.14, .19), (.20, .215), (.30, .215), (.32, .19), (.32, .14), (.16, .12)], M["fier"], r, (s * .47, .06, .04), m=30); tube("in", [(.00, .194), (.015, .21), (.07, .21), (.085, .197)], M["carm"], r, (s * .47, .06, .04), m=30); tube("g", [(.27, .138), (.25, .01)], M["roz2"], r, (s * .47, .06, .04), m=24)
        plate("ar", [(s * .56, -.10), (s * .72, .02), (s * .70, -.34), (s * .58, -.24)], -.02, .07, M["carm"], r, bevel=.02, top=.93); plate("l", [(s * .44, -.08), (s * .50, -.08), (s * .50, .10), (s * .44, .10)], .215, .235, M["roz"], r, bevel=.004)


def jaratic(M, r, stins=False):
    """Emberling: miez de jar în gheare negre. Stins, rămâne doar cărbunele, care se aprinde încet la loc."""
    import random; z = random.Random(8); m = carbune(.55 if stins else 1.0)
    if stins:
        for k in range(7): a = k * .9; q = .20 if k else 0; o = ball("c", z.uniform(.17, .25) if k else .30, (q * math.cos(a) * 1.25, q * math.sin(a) * 1.25, z.uniform(-.04, .05)), m, r, (1, z.uniform(.8, 1), .85), 10); o.rotation_euler = (0, 0, z.uniform(0, 3))
        return
    ball("m", .25, (0, -.02, .02), M["plasma"], r); 
    for k in range(5): a = math.radians(-90 + 72 * k + 36); o = ball("c", .165, (.25 * math.cos(a), -.02 + .25 * math.sin(a), .05), m, r, (1, .8, .9), 12); o.rotation_euler = (0, 0, a)
    for s in (-1, 1):
        plate("gh", [(s * .20, .12), (s * .40, .28), (s * .58, .16), (s * .60, -.14), (s * .42, -.50), (s * .46, -.14), (s * .38, .04), (s * .24, .00)], -.04, .07, M["fier"], r, bevel=.025, top=.93); plate("l", [(s * .48, .10), (s * .545, .04), (s * .53, -.16), (s * .50, -.14)], .065, .085, M["roz"], r, bevel=.004)
        plate("fl", [(s * .06, .24), (s * .20, .22), (s * .26, .50), (s * .15, .40), (s * .09, .62)], -.02, .06, M["roz"], r, bevel=.02, top=.8)
    plate("fl", [(-.07, .26), (.07, .26), (0, .72)], 0, .08, M["roz2"], r, bevel=.02, top=.75)


def cazan(M, r):
    """Boiler: sferă nituită, cu manometru și supape; presiunea se vede prin gratii."""
    ball("c", .38, (0, 0, 0), M["fier"], r, (1, 1, .9)); tube("br", [(-.05, .378), (-.04, .42), (.04, .42), (.05, .378)], M["otel"], r, (0, 0, .03), axis="Z", m=48); ball("foc", .235, (0, -.02, .18), M["plasma"], r, (1, 1, .75)); tube("ra", [(-.06, .23), (-.02, .275), (.06, .27), (.09, .235)], M["carm"], r, (0, -.02, .28), axis="Z", m=40, cap=False)
    for x in (-.11, 0, .11): plate("gr", [(x - .018, -.24), (x + .018, -.24), (x + .018, .20), (x - .018, .20)], .34, .385, M["negru"], r, bevel=.008)
    for k in range(12): a = k * math.pi / 6; ball("n", .026, (.40 * math.cos(a), .40 * math.sin(a), .075), M["aur"], r)
    for s in (-1, 1):
        tube("cos", [(.0, .085), (.22, .085), (.25, .11), (.33, .11), (.34, .07)], M["negru"], r, (s * .27, .24, .02), m=22); tube("g", [(.325, .07), (.31, .01)], M["roz"], r, (s * .27, .24, .02), m=20); plate("ar", [(s * .38, .16), (s * .66, .26), (s * .72, .02), (s * .60, -.24), (s * .40, -.10)], -.05, .07, M["carm"], r, bevel=.03, top=.9); plate("l", [(s * .52, .14), (s * .58, .15), (s * .60, -.08), (s * .55, -.10)], .065, .085, M["roz"], r, bevel=.004)
    tube("tun", [(.0, .09), (-.16, .08), (-.18, .10), (-.24, .10), (-.25, .06)], M["negru"], r, (0, -.32, .02), m=22)


def cuptor(M, r, sus=False):
    """Kiln: cuptor blindat. Cu ușile închise lovitura abia îl zgârie; deschise, i se vede miezul."""
    plate("c", [(-.32, .44), (.32, .44), (.50, .22), (.50, -.20), (.32, -.42), (-.32, -.42), (-.50, -.20), (-.50, .22)], -.16, .12, M["otel"], r, bevel=.05, top=.93); ball("foc", .30, (0, -.04, .06), M["plasma"], r, (1, 1, .42))
    plate("rs", [(-.36, .30), (.36, .30), (.30, .42), (-.30, .42)], .10, .22, M["otel"], r, bevel=.03, top=.94); plate("rj", [(-.30, -.40), (.30, -.40), (.34, -.31), (-.34, -.31)], .10, .20, M["otel"], r, bevel=.025)
    for s in (-1, 1):
        d = .27 if sus else 0
        plate("us", [(s * (.012 + d), .29), (s * (.34 + d * .72), .29), (s * (.43 + d * .62), .12), (s * (.43 + d * .62), -.14), (s * (.34 + d * .72), -.30), (s * (.012 + d), -.30)], .10, .27, M["fier"], r, bevel=.035, top=.95); plate("pl", [(s * (.07 + d), .21), (s * (.28 + d * .72), .21), (s * (.34 + d * .62), .07), (s * (.34 + d * .62), -.09), (s * (.28 + d * .72), -.22), (s * (.07 + d), -.22)], .26, .33, M["carm"], r, bevel=.03, top=.90)
        for y in (-.13, 0, .13): plate("fi", [(s * (.11 + d), y + .022), (s * (.27 + d * .75), y + .022), (s * (.27 + d * .75), y - .022), (s * (.11 + d), y - .022)], .32, .345, M["roz"], r, bevel=.005)
        tube("cos", [(.0, .08), (.20, .08), (.23, .105), (.30, .105), (.31, .06)], M["fier"], r, (s * .30, .34, -.02), m=22); tube("g", [(.30, .06), (.285, .01)], M["roz2"], r, (s * .30, .34, -.02), m=20); plate("ax", [(s * .48, .10), (s * .64, .05), (s * .64, -.12), (s * .48, -.16)], -.08, .06, M["otel"], r, bevel=.025)


# ---------- lumea 4: Nebuloasa Vie ----------
def vie(adanc="#3a0420", mijloc="#d1174f", varf="#ff9ab4", vine=1.0, sc=2.0, rug=.26, tare=1.5):
    """Țesut viu, roșu-roz: pielea lucește ud, marginea prinde lumină, vinele ard. Aceeași familie de culori ca toți inamicii."""
    n = N("vie"); o = n("ShaderNodeTexCoord").outputs["Object"]; f = n("ShaderNodeTexNoise", {"Vector": o, "Scale": 3.2, "Detail": 6.0, "Distortion": .8}).outputs[0]; fa = n("ShaderNodeLayerWeight", {0: .45}).outputs["Facing"]
    w = n("ShaderNodeVectorMath", {0: o, 1: n("ShaderNodeVectorMath", {0: n("ShaderNodeTexNoise", {"Vector": o, "Scale": 4.0}).outputs[1], "Scale": .28}, operation="SCALE").outputs[0]}, operation="ADD").outputs[0]
    e = n("ShaderNodeTexVoronoi", {"Vector": w, "Scale": sc}, feature="DISTANCE_TO_EDGE").outputs[0]; v = n.math("MULTIPLY", n.math("MULTIPLY", n.ramp(e, [(0, 1.0), (.045, 0.0)]), n.ramp(f, [(.46, 0.0), (.60, 1.0)])), vine)
    c = n.ramp(n.math("ADD", n.math("MULTIPLY", f, .55), n.math("MULTIPLY", fa, .75)), [(.22, lin(adanc)), (.55, lin(mijloc)), (1.0, lin(varf))]); g = n.math("ADD", v, n.math("MULTIPLY", n.math("POWER", fa, 2.4), .34))
    b = n("ShaderNodeBump", {"Height": n.math("ADD", n.math("MULTIPLY", f, .6), n.math("MULTIPLY", v, .4)), "Strength": .55, "Distance": .05}).outputs[0]
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": rug, "Coat Weight": .7, "Coat Roughness": .1, "Normal": b, "Emission Color": lin(varf), "Emission Strength": n.math("MULTIPLY", g, tare)}); n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .35}, aov_name="Metal"); return n.m


def os_(): return hull("os", "#d9c9c4", metal=.12, rough=.34, panel=.5, wear=.25, line=.2, seed=.4)


def fuior(puncte, r0, r1, mat, r, forma=1.0):
    """Tentacul: un șir de puncte, gros la rădăcină și subțire la vârf."""
    c = bpy.data.curves.new("f", "CURVE"); c.dimensions = "3D"; c.bevel_depth = 1.0; c.bevel_resolution = 4; s = c.splines.new("NURBS"); s.points.add(len(puncte) - 1); s.use_endpoint_u = True; s.order_u = 4; s.resolution_u = 6
    for i, (q, p) in enumerate(zip(s.points, puncte)): q.co = (*p, 1); q.radius = r0 + (r1 - r0) * (i / (len(puncte) - 1)) ** forma
    o = bpy.data.objects.new("f", c); bpy.context.collection.objects.link(o); c.materials.append(mat); bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o); o = bpy.data.objects.new("f", me); bpy.context.collection.objects.link(o); o.parent = r
    for p in me.polygons: p.use_smooth = True
    return o


def ochi(M, r, x, y, z, q, pupila=True):
    """Ochi aprins, cu pupilă în fantă: se vede și prin ceață."""
    ball("orb", q * 1.42, (x, y, z - q * .35), M["negru"], r, (1, 1, .7), 24); ball("oc", q, (x, y, z), M["roz2"], r, (1, 1, .7), 24)
    if pupila: ball("pu", q * .42, (x, y - q * .1, z + q * .55), M["negru"], r, (.55, 1.5, .6), 16)


def meduza(M, r):
    """Jelly: clopot cu coaste, inimă aprinsă și șase brațe care curg în sus, în urma lui."""
    m = vie(); m2 = vie("#7a0a30", "#ff4a7c", "#ffd0dc", .4); V, F = [], []; k, H = 60, 12
    for j in range(H + 1):
        t = j / H; a = t * math.pi * .60
        for i in range(k): u = 2 * math.pi * i / k; w = 1 + .055 * math.cos(u * 10) * t; V.append((.46 * math.sin(a) * w * math.cos(u), -.10 - .44 * math.cos(a) * 1.0 + .16, .36 * math.sin(a) * w * math.sin(u)))
    for j in range(H): F += [(j * k + i, j * k + (i + 1) % k, (j + 1) * k + (i + 1) % k, (j + 1) * k + i) for i in range(k)]
    me = bpy.data.meshes.new("cl"); me.from_pydata(V, [], F); me.validate(); o = bpy.data.objects.new("cl", me); bpy.context.collection.objects.link(o); me.materials.append(m); o.parent = r
    for p in me.polygons: p.use_smooth = True
    for i in range(10): u = 2 * math.pi * (i + .5) / 10; ball("lob", .062, (.45 * math.cos(u), .20, .35 * math.sin(u)), M["roz"], r, (1, 1, 1), 14)
    for s in (-1, 1): ochi(M, r, s * .155, -.17, .31, .072); plate("sp", [(s * .06, -.30), (s * .24, -.27), (s * .30, -.20), (s * .10, -.235)], .30, .36, os_(), r, bevel=.012)
    ball("inima", .10, (0, .02, .33), M["plasma"], r, (1.1, 1, .6)); 
    for i, x in enumerate((-.34, -.20, -.07, .07, .20, .34)): s = 1 if x > 0 else -1; q = .16 if i % 2 else .09; fuior([(x, .18, .05), (x * 1.05 + s * .05, .36, .08), (x * 1.1 - s * q * .6, .52, .04), (x * 1.3 + s * q * .5, .70, .05), (x * 1.2 - s * .02, .84, .02)], .058, .012, m2 if i in (1, 4) else m, r)


def balon(M, r):
    """Puffer: sac plin de spori, cu țepi de os și o gură mică; presiunea se vede prin piele."""
    m = vie("#4a0626", "#e02a5c", "#ff8fac", .8, 1.6, .2); o = os_(); ball("c", .40, (0, 0, 0), m, r, (1.06, 1, .86), 48)
    for i in range(16):
        a = 2 * math.pi * i / 16 + .2; t = tube("t", [(-.02, .055), (.05, .045), (.20, .006)], o, r, (.40 * math.cos(a) * 1.04, .39 * math.sin(a), .02), m=12); t.rotation_euler = (0, 0, a - math.pi / 2)
    for i in range(7): a = 2 * math.pi * i / 7 + .5; ball("sp", .070 if i % 2 else .052, (.235 * math.cos(a), .06 + .20 * math.sin(a), .285), M["plasma"], r, (1, 1, .6), 20)
    for s in (-1, 1): ochi(M, r, s * .165, -.19, .265, .085); plate("a", [(s * .36, .10), (s * .56, .30), (s * .66, .12), (s * .60, -.04), (s * .40, -.06)], -.02, .03, m, r, bevel=.018, top=.9)
    tube("gu", [(-.10, .05), (-.16, .085), (-.19, .08), (-.17, .03)], o, r, (0, -.25, .10), m=20); plate("cr", [(-.05, .30), (.05, .30), (.02, .60), (-.02, .60)], .0, .05, m, r, bevel=.015, top=.8)


def pandar(M, r):
    """Lurker: vânător din nor: cap lat de os, falcă deschisă plină de lumină și patru tentacule cu ventuze."""
    m = vie("#2c0318", "#a8113f", "#ff6f94", .7, 1.9); o = os_()
    body("cap", [(-.46, .10, .08, .02), (-.30, .28, .16, .02), (-.02, .36, .22, .02), (.26, .24, .18, 0), (.46, .06, .06, 0)], m, r, n=26, m=40, e=2.5)
    plate("coif", [(-.30, .06), (-.17, .34), (0, .42), (.17, .34), (.30, .06), (.20, -.12), (.07, -.04), (0, -.16), (-.07, -.04), (-.20, -.12)], .12, .27, o, r, bevel=.05, top=.80)
    for s in (-1, 1):
        plate("fa", [(s * .05, -.60), (s * .15, -.50), (s * .30, -.26), (s * .27, -.10), (s * .16, -.22), (s * .11, -.40)], .00, .12, o, r, bevel=.025, top=.9); ochi(M, r, s * .175, -.045, .245, .080, False); ball("oi", .048, (s * .10, .16, .27), M["roz2"], r, seg=16)
        for q, (a, b) in enumerate(((.30, .18), (.27, .30))):
            fuior([(s * a, .10 - q * .02, .02), (s * (.50 + .04 * q), .26 + .12 * q, .06), (s * (.70 - .10 * q), .12 + .34 * q, .02), (s * (.74 - .16 * q), -.16 + .60 * q, .08), (s * (.60 - .05 * q), -.30 + .92 * q, .02)], .085, .016, m, r)
            for t in range(4): u = t / 4; ball("v", .026 - .004 * t, (s * (.50 + .20 * u - .1 * q * u), .27 - .28 * u + q * (.12 + .5 * u), .14 - .02 * t), M["roz2"], r, seg=12)
    ball("gat", .13, (0, -.30, .03), M["plasma"], r, (1, 1.2, .6))


def tipar(M, r):
    """Eel: un segment lung, cu bot de os, crestă și o dungă aprinsă; în șir par un singur trup."""
    m = vie("#46051f", "#d81e50", "#ff8aa6", .4, 1.8, .2); o = os_()
    body("b", [(-.50, .03, .03, .0), (-.38, .13, .11, .0), (-.12, .19, .16, .0), (.20, .15, .13, .0), (.46, .07, .07, .0), (.60, .012, .02, .0)], m, r, n=28, m=30)
    plate("bot", [(-.10, -.30), (0, -.20), (.10, -.30), (.07, -.48), (0, -.56), (-.07, -.48)], .06, .16, o, r, bevel=.03, top=.8); plate("d", [(-.022, -.16), (.022, -.16), (.03, .10), (.014, .44), (-.014, .44), (-.03, .10)], .13, .19, M["roz2"], r, bevel=.008)
    for s in (-1, 1):
        ochi(M, r, s * .105, -.255, .125, .052, False)
        for k in range(3): y = -.06 + k * .19; q = 1 - k * .22; plate("ari", [(s * .12, y + .06), (s * (.14 + .24 * q), y + .17), (s * (.14 + .17 * q), y + .02), (s * .12, y - .05)], -.01, .045, M["roz"] if k == 0 else m, r, bevel=.012, top=.9)


# ---------- lumea 5: Orizontul Negru ----------
def obsidian(seed=0.0, rosu=.5):
    """Sticlă neagră, tăiată în fețe; muchiile prind lumina albă a inelului, iar pe dinăuntru mai arde ceva roșu."""
    n = N("obs"); o = n("ShaderNodeTexCoord").outputs["Object"]; v = n("ShaderNodeVectorMath", {0: o, 1: (seed, seed, 0)}, operation="ADD").outputs[0]; f = n("ShaderNodeTexNoise", {"Vector": v, "Scale": 2.6, "Detail": 5.0}).outputs[0]; ge = n("ShaderNodeNewGeometry").outputs["Pointiness"]; fa = n("ShaderNodeLayerWeight", {0: .4}).outputs["Facing"]
    e = n("ShaderNodeTexVoronoi", {"Vector": v, "Scale": 3.4}, feature="DISTANCE_TO_EDGE").outputs[0]; cr = n.math("MULTIPLY", n.ramp(e, [(0, 1.0), (.03, 0.0)]), n.ramp(f, [(.50, 0.0), (.60, 1.0)]))
    c = n.mix(n.ramp(ge, [(.56, 0.0), (.68, .8)]), n.ramp(f, [(.3, (.004, .003, .007, 1)), (.7, (.030, .012, .024, 1))]), (.80, .62, .52, 1)); g = n.math("ADD", n.math("MULTIPLY", cr, rosu), n.math("MULTIPLY", n.math("POWER", fa, 3.0), .22))
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Metallic": .0, "Roughness": .24, "Coat Weight": .35, "Coat Roughness": .08, "Emission Color": lin("#ff2a56"), "Emission Strength": n.math("MULTIPLY", g, 1.7)}); n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .8}, aov_name="Metal"); return n.m


def fildes(): return hull("fildes", "#e8c98e", metal=.35, rough=.30, panel=.22, wear=.35, line=.45, seed=.31)


def pereche(M, r):
    """Binary: jumătate de inel cu o stea mică prinsă în el; doi se învârt unul în jurul altuia."""
    ob, fi = obsidian(1), fildes(); ball("stea", .20, (0, -.02, .06), M["plasma"], r, (1, 1, .8), 40); tube("gh", [(-.05, .205), (-.05, .25), (.05, .25), (.05, .205)], ob, r, (0, -.02, .06), m=36).rotation_euler = (math.radians(90), 0, 0)
    for s in (-1, 1):
        P = [(.34, -58), (.36, -20), (.36, 20), (.33, 62), (.46, 74), (.56, 40), (.60, 0), (.56, -40), (.42, -78)]; plate("arc", [(s * q * math.cos(math.radians(a)), q * math.sin(math.radians(a))) for q, a in P], -.09, .11, ob if s < 0 else fi, r, bevel=.035, top=.92)
        for a in (-34, 0, 34): c, n_ = math.cos(math.radians(a)), math.sin(math.radians(a)); plate("lu", [(s * (.42 * c - .03 * n_), .42 * n_ + .03 * c), (s * (.52 * c - .025 * n_), .52 * n_ + .025 * c), (s * (.52 * c + .025 * n_), .52 * n_ - .025 * c), (s * (.42 * c + .03 * n_), .42 * n_ - .03 * c)], .10, .135, M["roz"], r, bevel=.006)
        plate("sp", [(s * .10, .22), (s * .36, .10), (s * .38, .0), (s * .12, .12)], -.05, .04, M["otel"], r, bevel=.018)
    plate("ci", [(-.10, -.30), (.10, -.30), (.05, -.62), (0, -.70), (-.05, -.62)], -.04, .10, fi, r, bevel=.025, top=.7); tube("mo", [(.28, .08), (.44, .11), (.48, .09), (.45, .02)], M["negru"], r, (0, 0, 0), m=24)


def rasunet(M, r):
    """Echo: trei măști una în spatele celeilalte, ca un sunet care se repetă; gura din mijloc trage."""
    ob, fi = obsidian(4, .3), fildes(); F = lambda q, d: [(0, -.52 * q + d), (.20 * q, -.34 * q + d), (.40 * q, -.02 * q + d), (.34 * q, .26 * q + d), (.13 * q, .16 * q + d), (0, .30 * q + d), (-.13 * q, .16 * q + d), (-.34 * q, .26 * q + d), (-.40 * q, -.02 * q + d), (-.20 * q, -.34 * q + d)]
    plate("m3", F(1.36, .22), -.18, -.06, ob, r, bevel=.03, top=.95); plate("d3", F(1.26, .205), -.07, -.050, M["roz"], r, bevel=.004); plate("n3", F(1.19, .20), -.06, -.030, ob, r, bevel=.01); plate("m2", F(1.10, .10), -.05, .08, M["carm"], r, bevel=.03, top=.94); plate("d2", F(.98, .085), .075, .088, M["roz"], r, bevel=.004); plate("n2", F(.92, .075), .08, .11, ob, r, bevel=.01); plate("m1", F(.86, -.03), .09, .24, fi, r, bevel=.045, top=.84)
    for s in (-1, 1): plate("oc", [(s * .055, -.10), (s * .21, -.01), (s * .20, .05), (s * .07, -.02)], .215, .25, M["roz2"], r, bevel=.008); tube("an", [(.20, .02), (.62, .008)], M["otel"], r, (s * .44, .04, -.08), m=10)
    ball("gu", .072, (0, -.25, .23), M["plasma"], r, (1, 1, .6), 24); tube("mo", [(.30, .08), (.48, .12), (.52, .09), (.49, .02)], M["negru"], r, (0, .06, -.08), m=24)


def palnie(M, r):
    """Sinkhole: un gol negru perfect, prins într-o cușcă de fildeș, cu discul lui de materie."""
    ob, fi = obsidian(9, .7), fildes(); n = N("gol"); fa = n("ShaderNodeLayerWeight", {0: .5}).outputs["Facing"]; e = n("ShaderNodeEmission", {0: n.ramp(fa, [(.74, (0, 0, 0, 1)), (.88, (1.0, .22, .34, 1)), (.97, (1, .90, .84, 1))]), 1: 1.5}); n("ShaderNodeOutputMaterial", {0: e.outputs[0]}); ball("gol", .25, (0, 0, .10), n.m, r, (1, 1, 1), 48)
    d = tube("disc", [(-.010, .33), (.0, .40), (.010, .33)], M["plasma"], r, (0, 0, .10), m=64); d.rotation_euler = (math.radians(68), 0, 0)
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2; c, s = math.cos(a), math.sin(a); L = lambda u, v: (u * c - v * s, u * s + v * c)
        plate("br", [L(.30, -.13), L(.30, .13), L(.52, .20), L(.70, .07), L(.70, -.07), L(.52, -.20)], -.12, .10, fi if k % 2 else ob, r, bevel=.045, top=.86); plate("lu", [L(.44, -.03), L(.44, .03), L(.62, .02), L(.62, -.02)], .09, .12, M["roz"], r, bevel=.005)
        plate("gh", [L(.33, .10), L(.30, .20), L(.13, .33), L(.10, .28), L(.24, .17)], .02, .16, ob, r, bevel=.02, top=.8)
    for s in (-1, 1): tube("mo", [(.42, .055), (.56, .08), (.60, .06), (.57, .02)], M["negru"], r, (s * .20, .02, -.04), m=18)


def secera(M, r):
    """Reaver: lamă de pendul atârnată de un braț; miezul se vede doar între cele două tăișuri."""
    ob, fi = obsidian(13, .4), fildes(); plate("br", [(-.055, .10), (.055, .10), (.035, .86), (-.035, .86)], -.05, .07, fi, r, bevel=.02, top=.8); tube("nod", [(-.07, .10), (-.07, .13), (.07, .13), (.07, .10)], M["otel"], r, (0, .84, .02), axis="Z", m=24); ball("n", .07, (0, .84, .08), M["roz2"], r, seg=18)
    for s in (-1, 1):
        plate("la", [(s * .06, .20), (s * .30, .16), (s * .58, .24), (s * .80, .44), (s * .74, .06), (s * .50, -.26), (s * .20, -.44), (s * .02, -.48), (s * .05, -.30), (s * .16, -.20), (s * .20, -.02), (s * .10, .08)], -.06, .09, ob, r, bevel=.03, top=.95)
        plate("ta", [(s * .02, -.50), (s * .20, -.46), (s * .52, -.27), (s * .77, .06), (s * .82, .46), (s * .70, .10), (s * .47, -.20), (s * .20, -.37), (s * .02, -.42)], .02, .115, fi, r, bevel=.018, top=.97); plate("lu", [(s * .28, .06), (s * .52, .13), (s * .60, .20), (s * .50, .04), (s * .30, -.03)], .08, .115, M["roz"], r, bevel=.006)
    ball("mz", .135, (0, -.06, .06), M["plasma"], r, (1, 1.1, .7), 30); tube("gu", [(-.27, .05), (-.33, .075), (-.36, .07), (-.34, .02)], M["negru"], r, (0, 0, .07), m=18)


def job(name):
    """Întoarce (nume cadru, l, h, funcție care pregătește scena)."""
    J = []
    def banks(n, w, h, f, cnt, ang, pitch=8):
        for k in range(cnt):
            def go(k=k):
                r = empty("r"); q = empty("q", r); f(mats(), q); r.rotation_euler = (math.radians(pitch), 0, 0); q.rotation_euler = (0, math.radians(ang * (2 * k / (cnt - 1) - 1)), 0)
            J.append((f"{n}.{k}", w, h, go))
    if name == "roi": banks("roi", 52, 40, roi, 9, 46)
    if name == "tunar": banks("tunar", 60, 52, tunar, 7, 26)
    if name == "kamikaze": banks("kamikaze", 40, 60, kamikaze, 9, 60)
    if name == "scutier": banks("scutier", 64, 52, scutier, 7, 26)
    if name == "reparator": banks("reparator", 60, 60, reparator, 7, 26)
    if name == "teleportat": banks("teleportat", 48, 56, teleportat, 9, 60)
    if name == "divizor": banks("divizor", 60, 48, divizor, 7, 30)
    if name == "centura":
        banks("oglinda", 64, 56, oglinda, 7, 26); banks("oglinda_o", 64, 56, lambda M, r: oglinda(M, r, True), 7, 26); banks("geoda", 56, 64, geoda, 7, 34); banks("geoda_p", 64, 60, lambda M, r: geoda(M, r, True), 7, 34); banks("prisma", 56, 56, prisma, 7, 26); banks("legat", 60, 56, legat, 7, 30)
    if name == "forja":
        banks("cenusa", 60, 52, cenusa, 7, 26); banks("jaratic", 52, 56, jaratic, 7, 34); J.append(("jaratic_j.0", 44, 44, lambda: jaratic(mats(), empty("r"), True))); banks("cazan", 60, 56, cazan, 7, 28); banks("cuptor", 60, 56, cuptor, 7, 26); banks("cuptor_o", 60, 56, lambda M, r: cuptor(M, r, True), 7, 26)
    if name == "nebula":
        banks("meduza", 60, 66, meduza, 7, 30); banks("balon", 64, 60, balon, 7, 34); banks("pandar", 72, 68, pandar, 7, 26); banks("tipar", 48, 60, tipar, 7, 40)
    if name == "orizont":
        banks("pereche", 56, 60, pereche, 7, 34); banks("rasunet", 60, 60, rasunet, 7, 28); banks("palnie", 64, 64, palnie, 7, 26); banks("secera", 72, 68, secera, 7, 30)
    if name == "mina":
        for k in range(6):
            def go(k=k): r = empty("r"); q = empty("q", r); mina(mats(), q); r.rotation_euler = (math.radians(14), math.radians(10), 0); q.rotation_euler = (0, 0, math.radians(15 * k))
            J.append((f"mina.{k}", 48, 48, go))
    if name == "boss":
        for k in range(8): J.append((f"straja.{k}", 92, 96, lambda k=k: boss_corp(mats(), empty("r"), k / 7)))
        for s, n in ((-1, "st"), (1, "dr")):
            J.append((f"brat_{n}", 64, 68, lambda s=s: boss_brat(mats(), empty("r"), s))); J.append((f"ciot_{n}", 64, 36, lambda s=s: boss_brat(mats(), empty("r"), s, True)))
    if name == "decor":
        J.append(("satelit", 124, 60, lambda: satelit(empty("r")))); J.append(("statie", 224, 120, lambda: statie(empty("r"))))
        for k in range(8): J.append((f"ciob.{k}", 24, 24, lambda k=k: ciob(mats(), empty("r"), k)))
    if name == "decor2":
        J.append(("luna", 116, 116, lambda: luna(empty("r")))); J.append(("santier", 124, 140, lambda: santier(empty("r")))); J.append(("epava", 120, 72, lambda: epava(empty("r", None, (0, .1, 0)))))
        for k in range(4): J.append((f"asteroid.{k}", 64, 60, lambda k=k: asteroid(empty("r"), k)))
    if name == "prada":
        for k in range(12):
            def go(k=k): r = empty("r"); q = empty("q", r); moneda(q); r.rotation_euler = (math.radians(12), 0, 0); q.rotation_euler = (0, math.radians(30 * k / 2), 0)
            J.append((f"moneda.{k}", 24, 24, go))
        for f in ("rapid", "dubla", "scut", "magnet"): J.append((f"bonus_{f}", 44, 44, lambda f=f: capsula(empty("r"), f)))
    return J


SCARA = {"roi": 1.14, "tunar": 1.2, "kamikaze": 1.15, "scutier": 1.15, "mina": 1.15, "reparator": 1.15, "teleportat": 1.2, "divizor": 1.2, "oglinda": 1.2, "geoda": 1.2, "prisma": 1.15, "legat": 1.15, "cenusa": 1.15, "jaratic": 1.15, "cazan": 1.12, "cuptor": 1.15, "meduza": 1.15, "balon": 1.12, "pandar": 1.15, "tipar": 1.15, "pereche": 1.12, "rasunet": 1.15, "palnie": 1.12, "secera": 1.12, "straja": 1.64, "brat": 1.6, "ciot": 1.6, "moneda": 1.0, "bonus": 1.0, "statie": 1.35, "luna": 1.3, "santier": 1.25, "epava": 1.3, "asteroid": 1.0}
if __name__ == "__main__":
    out = sys.argv[1]; os.makedirs(out, exist_ok=True)
    for g in sys.argv[2].split(","):
        for n, w, h, go in job(g):
            if len(sys.argv) > 3 and n not in sys.argv[3].split(","): continue
            reset(); studio(1.5 if g == "prada" else .95); go(); base = n.split(".")[0].split("_")[0]; k = SCARA.get(base, 1)
            w, h = int(math.ceil(w * k / 2) * 2), int(math.ceil(h * k / 2) * 2); look = (0, -.12) if base == "straja" else (0, -.17) if base == "brat" else (0, 0) if base != "statie" else (0, -.9)
            camera(w, h, look); bpy.context.scene.camera.data.ortho_scale = max(w, h) / (PX * k)
            c, m = bake(shot()); np.savez_compressed(f"{out}/{n}.npz", c=c, m=m)
