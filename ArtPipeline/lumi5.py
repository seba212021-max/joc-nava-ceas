"""Decorul lumii 5, Orizontul Negru: aceeași foaie de 1024 × 1024 puncte, cu patru ferestre. Masca spune cât luminează singură materia; restul luminii vine din inelul găurii negre, în shader.
lumi5.py <iesire> orizont [ss] [mostre]"""
from lumi import *
from lumi3 import teava, mix_, cilindru, lampa
import lumi, random


def carena(name, culoare, seed=0.0, uzura=1.0, sc=1.0):
    """Tablă de navă moartă: panouri de mărimi diferite, arsuri, vopsea sărită până la metal, zgârieturi de praf."""
    n = N(name); po = n("ShaderNodeNewGeometry").outputs["Position"]; v = n("ShaderNodeVectorMath", {0: po, 1: (seed, seed * .7, 0)}, operation="ADD").outputs[0]
    f = n("ShaderNodeTexNoise", {"Vector": v, "Scale": .8 * sc, "Detail": 8.0, "Roughness": .6}).outputs[0]; g = n("ShaderNodeTexNoise", {"Vector": v, "Scale": 6.0 * sc, "Detail": 6.0}).outputs[0]; st = n("ShaderNodeTexNoise", {"Vector": n("ShaderNodeVectorMath", {0: v, 1: (7.0, .5, 1.0)}, operation="MULTIPLY").outputs[0], "Scale": 2.2 * sc, "Detail": 4.0}).outputs[0]
    b = n("ShaderNodeTexBrick", {"Vector": v, "Scale": 1.0 * sc, "Mortar Size": .012, "Brick Width": .95, "Row Height": .52, "Color1": (.62, .62, .62, 1), "Color2": (1, 1, 1, 1)}); b2 = n("ShaderNodeTexBrick", {"Vector": n("ShaderNodeVectorMath", {0: v, 1: (1.0, 1.0, 1.0)}, operation="ADD").outputs[0], "Scale": 2.7 * sc, "Mortar Size": .010, "Brick Width": .8, "Row Height": .4, "Color1": (.8, .8, .8, 1), "Color2": (1, 1, 1, 1)}); ge = n("ShaderNodeNewGeometry").outputs["Pointiness"]
    c = n("ShaderNodeMix", {6: lin(culoare), 7: b.outputs["Color"], 0: .55}, data_type="RGBA", blend_type="MULTIPLY").outputs[2]; gol = n.ramp(f, [(.50, 0.0), (.56, uzura)])
    c = n.mix(n.math("MULTIPLY", gol, .8), c, lin("#8b93a3")); c = n.mix(n.math("MULTIPLY", n.ramp(st, [(.48, 0.0), (.72, 1.0)]), .75), c, (.006, .006, .009, 1)); c = n.mix(n.math("MULTIPLY", n.math("MAXIMUM", b.outputs["Fac"], n.math("MULTIPLY", b2.outputs["Fac"], .6)), .85), c, (.003, .003, .005, 1)); c = n.mix(n.math("MULTIPLY", n.ramp(ge, [(.515, 0.0), (.57, 1.0)]), .7), c, (.80, .84, .92, 1))
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Metallic": .7, "Roughness": n.math("ADD", .26, n.math("MULTIPLY", g, .34)), "Normal": n("ShaderNodeBump", {"Height": n.math("SUBTRACT", n.math("ADD", n.math("MULTIPLY", g, .16), n.math("MULTIPLY", f, .5)), n.math("ADD", b.outputs["Fac"], n.math("MULTIPLY", b2.outputs["Fac"], .5))), "Strength": .6, "Distance": .06}).outputs[0]})
    n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .0}, aov_name="Metal"); return n.m


def fuior(name, c0, c1, p=1.0):
    """Materie întinsă în fire care luminează: miez alb, margini care se pierd."""
    n = N(name); po = n("ShaderNodeNewGeometry").outputs["Position"]; f = n("ShaderNodeTexNoise", {"Vector": n("ShaderNodeVectorMath", {0: po, 1: (1.0, .35, 1.0)}, operation="MULTIPLY").outputs[0], "Scale": 2.6, "Detail": 6.0, "Distortion": 1.2}).outputs[0]; fa = n("ShaderNodeLayerWeight", {0: .5}).outputs["Facing"]
    k = n.math("MULTIPLY", n.ramp(f, [(.36, .25), (.62, 1.0)]), n.math("SUBTRACT", 1.0, n.math("MULTIPLY", fa, .8))); e = n("ShaderNodeEmission", {0: n.mix(k, lin(c0), lin(c1)), 1: n.math("MULTIPLY", k, p)}); o = n("ShaderNodeMixShader", {0: k, 1: n("ShaderNodeBsdfTransparent").outputs[0], 2: e.outputs[0]}).outputs[0]
    n("ShaderNodeOutputMaterial", {0: o}); n("ShaderNodeOutputAOV", {"Value": k}, aov_name="Metal"); return n.m


def bloc(x, y, z, w, h, d, mat, rot=0.0, bv=.05, top=.94, incl=(0, 0)):
    o = plate("bloc", [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)], -d, 0, mat, None, bevel=min(bv, w * .3, h * .3), top=top); o.location = (x, y, z); o.rotation_euler = (*incl, rot); return o


def tabla(x, y, z, r0, mat, r, k=8, gros=.12, lung=1.0, incl=.35):
    """Bucată de carenă smulsă, cu marginea ruptă."""
    a0 = r.random() * 6.3; P = [(r0 * r.uniform(.6, 1.15) * math.cos(a0 + i * 2 * math.pi / k), r0 * lung * r.uniform(.6, 1.15) * math.sin(a0 + i * 2 * math.pi / k)) for i in range(k)]; o = plate("tabla", P, -gros, 0, mat, None, bevel=.03, top=.97); o.location = (x, y, z); o.rotation_euler = (r.uniform(-incl, incl), r.uniform(-incl, incl), r.uniform(0, 6.3)); return o


def epava(x, y, L, R, M, r, lu, rot=0.0, sens=1):
    """O navă ruptă: coaste goale spre mijlocul foii, blindaj rămas în spate, motoare stinse, punte cu turnuri."""
    g = bpy.data.objects.new("epava", None); bpy.context.collection.objects.link(g); g.location = (x, y, -2.8); g.rotation_euler = (0, 0, rot); prof = lambda t: R * (.42 + .72 * math.sin(min(1, t * 1.35 + .12) * math.pi * .5)) * (1 - .30 * max(0, t - .7) / .3)
    n = int(L / .74)
    for i in range(n):   # coastele
        t = i / (n - 1); q = prof(t); yy = (t - .5) * L; tube("coasta", [(-.10, q * .88), (-.10, q * .97), (.10, q * .97), (.10, q * .88)], M[1], g, (0, yy, 0), m=48).scale = (1, 1, .62)
    for a in (-1.0, -.45, .1, .6, 1.05):   # lonjeroanele
        teava_ = [(prof(k / 12) * .96 * math.sin(a), (k / 12 - .5) * L, prof(k / 12) * .60 * math.cos(a)) for k in range(13) if k / 12 < r.uniform(.72, 1.05)]; o = teava(teava_, .075, M[2]); o.parent = g
    def lespede(xs, ys, z, m, mic=2, t=.96):   # o placă mare de blindaj: colțuri tăiate, trape și nervuri pe ea
        (xa, xb), (ya, yb) = xs, ys; c = min(abs(xb - xa), abs(yb - ya)) * .28; f = r.uniform(.4, 1.3); P = [(xa + c * f, ya), (xb, ya + r.uniform(0, .18)), (xb, yb - c), (xb - c, yb), (xa, yb - r.uniform(0, .18)), (xa, ya + c * f)]; o = plate("pl", P, -.16, 0, M[m], g, bevel=.05, top=t); o.location = (0, 0, z)
        for _ in range(mic): u, v = r.uniform(xa + .25, xb - .25), r.uniform(ya + .4, yb - .4); w, h = r.choice(((.10, .34), (.22, .10), (.16, .16), (.07, .60))); d = plate("gr", [(u - w, v - h), (u + w, v - h), (u + w, v + h), (u - w, v + h)], z - .02, z + r.uniform(.05, .13), M[r.choice((0, 1, 1, 2))], g, bevel=.02, top=.82)
        return o
    Y = lambda t: (t - .5) * L
    for s in (-1, 1):   # centura laterală, apoi puntea de sus; se termină la înălțimi diferite, ca o ruptură
        t = .03
        while t < r.uniform(.50, .66): l = r.uniform(.17, .27); q = prof(t + l * .5); e = lespede(sorted((s * q * .60, s * q * 1.06)), (Y(t) + .04, Y(t + l) - .04), q * .30, r.choice((0, 0, 1))); e.rotation_euler = (0, s * .42, s * -.03); e.location.x -= s * q * .12; e.location.z += q * .34 * .8; t += l
        t = .06
        while t < r.uniform(.44, .60): l = r.uniform(.20, .32); q = prof(t + l * .5); lespede(sorted((s * .10, s * q * .62)), (Y(t) + .03, Y(t + l) - .03), q * .62 + .05, r.choice((0, 0, 2)), 3); t += l
        for k in range(4): t = r.uniform(.56, .80); q = prof(t); o = tabla(0, 0, 0, r.uniform(.28, .62), r.choice(M), r, r.randint(5, 7), .07, r.uniform(1.1, 2.0), .5); o.parent = g; o.location = (s * q * r.uniform(.3, 1.0), Y(t), q * r.uniform(.3, .62))
    for k, dx in enumerate((-.62, 0, .62)): c = tube("motor", [(.6, R * .10), (.4, R * .19), (.05, R * .17), (-.30, R * .23), (-.72, R * .27), (-.72, R * .22), (-.2, R * .08)], M[1 + k % 2], g, (dx * R * .82, -L * .5 + .15, .10 + .25 * (k == 1)), m=36)
    z = prof(.25) * .62   # turnul de comandă, în trepte, și catargul căzut
    for w, h, t, d in ((1.15, 2.3, .22, .30), (.80, 1.5, .20, .58), (.46, .7, .17, .84)): o = plate("tu", [(-w / 2, -h / 2 + .2), (-w / 2 + .2, -h / 2), (w / 2 - .2, -h / 2), (w / 2, -h / 2 + .2), (w * .36, h / 2), (-w * .36, h / 2)], z - .1, z + d, M[1 if d == .58 else 0], g, bevel=.05, top=.86); o.location = (0, Y(t), 0)
    o = teava([(.1, Y(.22), z + .8), (.7, Y(.34), z + .7), (1.5, Y(.40), z + .3)], .05, M[2]); o.parent = g
    for t in (.40, .50): q = prof(t); tube("tr", [(.0, .46), (.18, .42), (.30, .30), (.32, .0)], M[2], g, (0, Y(t), q * .62 + .05), axis="Z", m=8); [tube("tv", [(0, .07), (.95, .06), (.97, .09), (1.12, .09)], M[1], g, (a, Y(t) + .2, q * .62 + .22), m=14) for a in (-.14, .14)]
    for k in range(6): t = r.uniform(.08, .5); s = r.choice((-1, 1)); q = prof(t); ball("lampa", .05, (s * q * .40, Y(t), q * .62 + .10), lu, g, seg=12)
    return g


def poarta(cx, cy, R, a0, a1, M, r, lu, n=None, z=-3.0, sc=1.0):
    """Arc dintr-un inel uriaș: segmente cu cleme, un canal luminos pe dinăuntru, capete rupte."""
    n = n or max(3, int((a1 - a0) * R / (1.5 * sc)))
    for i in range(n):
        a = a0 + (i + .5) * (a1 - a0) / n; w = R * (a1 - a0) / n; j = r.uniform(-.06, .06) if 0 < i < n - 1 else r.uniform(-.35, .35); X, Y = cx + (R + j) * math.cos(a), cy + (R + j) * math.sin(a); rot = a + math.pi / 2 + (r.uniform(-.04, .04) if 0 < i < n - 1 else r.uniform(-.2, .2)); c, s = math.cos(a), math.sin(a)
        bloc(X, Y, z, w * .95, 1.05 * sc, .9 * sc, M[i % 2], rot, .10, .86); bloc(X + c * .30 * sc, Y + s * .30 * sc, z + .16, w * .62, .26 * sc, .3, M[2], rot, .04, .8); bloc(X - c * .34 * sc, Y - s * .34 * sc, z + .10, w * .72, .10 * sc, .2, lu if r.random() < .75 else M[1], rot, .01, .98)
        if i % 3 == 1: bloc(X, Y, z + .30, .34 * sc, 1.36 * sc, 1.2 * sc, M[2], rot, .08, .84); bloc(X + c * .80 * sc, Y + s * .80 * sc, z, .22 * sc, .55 * sc, .4, M[1], rot, .05, .6)


def orizont():
    r = random.Random(61); M = [carena("m0", "#4a5266", 0), carena("m1", "#30343f", 7, .7), carena("m2", "#6d6a66", 13, .9)]; N_ = [carena("n0", "#262a36", 3, .5, .8), carena("n1", "#1b1d26", 17, .35, .8), carena("n2", "#4c5060", 23, .8, .8)]; A = [carena("a0", "#8a8f9c", 5, .5, .8), carena("a1", "#565d6e", 11, .8, .8), carena("a2", "#a59c88", 19, .4, .8)]
    lu, lr = lampa("lu", "#dff2ff", 2.2, .9), lampa("lr", "#9fd8ff", 1.3, .75); S = [stanca("s0", "#0d0f15", "#2a2e3a", 0), stanca("s1", "#101015", "#38363a", 9)]; F = [fuior("f0", "#6f8fc4", "#f2f8ff", 1.25), fuior("f1", "#a08f86", "#fff6e6", 1.15)]
    # fereastra 1 (0–16): cimitirul de nave
    for y, x, L, R, rot in ((6, 2.5, 12, 2.3, .20), (22, 13.6, 10, 2.0, math.pi - .26), (38, 2.3, 11, 2.2, -.16), (54, 13.4, 13, 2.4, math.pi + .18)): epava(x, y, L, R, M, r, lu, rot)
    for _ in range(64): s = r.choice((-1, 1)); tabla(8 + s * r.uniform(2.2, 6.6), r.uniform(0, H), r.uniform(-3.6, -1.2), r.uniform(.10, .62), r.choice(M), r, r.randint(5, 8), .07, r.uniform(.6, 1.6), .9)
    for _ in range(20): x, y, a = 8 + r.choice((-1, 1)) * r.uniform(2.6, 6), r.uniform(0, H), r.uniform(0, 3.1); teava([(x, y, -2.4), (x + math.cos(a) * r.uniform(.5, 1.6), y + math.sin(a) * r.uniform(.5, 1.6), -2.2)], r.uniform(.03, .07), M[1])
    # fereastra 2 (16–32): inelul de materie, șuvoaie oblice de gheață, piatră și lumină
    for k in range(4):
        y0 = k * 16 + 3; C = lambda t: (15 + 18 * t, y0 + 9 * t + 1.6 * math.sin(t * 3.1 + k), -3.4)   # taie fereastra pe diagonală
        for j in range(26): d = r.gauss(0, 1.5); f0 = r.uniform(0, 6); a, b = sorted((r.uniform(-.1, 1.0), r.uniform(-.1, 1.0))); b = max(b, a + .22); teava([(C(a + (b - a) * i / 14)[0], C(a + (b - a) * i / 14)[1] + d + .18 * math.sin(i * .5 + f0), -3.8 + r.uniform(0, .05)) for i in range(15)], r.choice((.018, .028, .045, .075)), F[1 if r.random() < .4 else 0])
        for j in range(30):
            t = r.uniform(-.05, 1.05); p = C(t); q = r.random() ** 2.6 * 1.15 + .12; o = asteroid("a", q, r.choice(S), (p[0], p[1] + r.gauss(0, 1.9), -2.6 + r.uniform(-.4, .6)), r, r.uniform(.5, .8)); o.rotation_euler = (0, 0, .46 + r.uniform(-.25, .25) + math.pi / 2)
    for y, s, q in ((9, 1, 2.5), (25, -1, 2.9), (41, 1, 2.7), (57, -1, 2.4)): asteroid("mare", q, S[0], (24 - s * 8.4, y, -2.6), r, .8)
    # fereastra 3 (32–48): porțile frânte, arcuri uriașe care ies din margini
    for y, s, R, u in ((8, 1, 6.6, 1.15), (24, -1, 7.4, 1.05), (40, 1, 7.0, 1.2), (56, -1, 6.4, 1.1)):
        cx = 40 - s * 11.6; m = 0 if s > 0 else math.pi; poarta(cx, y, R, m - u, m + u, A, r, lu, sc=1.25); poarta(cx, y, R - 2.2, m - u * .8, m + u * .55, A, r, lr, z=-3.8, sc=.7)
        for a in (-.5, .1, .6): X = cx + (R - 1) * math.cos(m + a); Y = y + (R - 1) * math.sin(m + a); teava([(cx + (R - 2) * math.cos(m + a), y + (R - 2) * math.sin(m + a), -3.5), (X, Y, -3.0), (cx + (R - .3) * math.cos(m + a * .9), y + (R - .3) * math.sin(m + a * .9), -3.0)], .13, A[1])
        for _ in range(9): a = m + r.uniform(-u - .5, u + .5); d = R + r.uniform(-1.4, 2.0); bloc(cx + d * math.cos(a), y + d * math.sin(a), r.uniform(-3.4, -1.6), r.uniform(.2, .8), r.uniform(.2, .6), .3, r.choice(A), r.uniform(0, 3), .05, .8, (r.uniform(-.7, .7), r.uniform(-.7, .7)))
    for y in range(4, 64, 8):   # cabluri întinse, trase toate în aceeași parte
        s = 1 if (y // 8) % 2 else -1; x = 40 - s * 8.6; teava([(x + s * t * 5.6, y + 1.1 * math.sin(t * 2.6) + t * t * 2.4, -4.2) for t in [i / 16 for i in range(17)]], r.uniform(.035, .07), A[1])
    # fereastra 4 (48–64): marginea; totul se rupe în așchii negre, lungite spre gol
    for k in range(120):
        s = r.choice((-1, 1)); d = 8.6 - 5.4 * r.random() ** 1.7; x, y = 56 + s * d, r.uniform(0, H); q = r.uniform(.16, .95) * (.35 + .65 * d / 8.6); l = q * r.uniform(2.0, 5.2); a = r.gauss(0, .16)
        P = [(0, l * .5), (q * .32, l * r.uniform(.05, .25)), (q * .22, -l * .3), (0, -l * .5), (-q * .26, -l * r.uniform(.1, .3)), (-q * .30, l * r.uniform(0, .2))]; o = plate("as", P, -q * .4, 0, r.choice(N_), None, bevel=.04, top=.62); o.location = (x, y, r.uniform(-4, -1.6)); o.rotation_euler = (r.uniform(-.3, .3), r.uniform(-.5, .5), a)
        if r.random() < .35: teava([(x + math.sin(-a) * l * .5 + .03 * math.sin(i), y + l * .5 + i * .32 * r.uniform(.8, 1.1), -3) for i in range(r.randint(4, 11))], r.uniform(.012, .035), F[0])
    for y, s, R in ((12, 1, 5.2), (33, -1, 5.8), (54, 1, 5.4)): poarta(56 - s * 10.4, y, R, (0 if s > 0 else math.pi) - .75, (0 if s > 0 else math.pi) + .75, N_, r, lr, sc=1.0)
    bpy.context.view_layer.update()
    for o in [o for o in bpy.context.scene.objects if o.type == "MESH"]:
        Q = [o.matrix_world @ Vector(c) for c in o.bound_box]; x0, x1, y0, y1 = min(p.x for p in Q), max(p.x for p in Q), min(p.y for p in Q), max(p.y for p in Q)
        for dx, dy in ((dx, dy) for dx in (-W, 0, W) for dy in (-H, 0, H) if dx or dy):
            if x1 + dx > 0 and x0 + dx < W and y1 + dy > 0 and y0 + dy < H and y1 - y0 < 70:
                c = o.copy(); mw = o.matrix_world.copy(); c.parent = None; mw.translation.x += dx; mw.translation.y += dy; c.matrix_world = mw; bpy.context.collection.objects.link(c)


def cer_orizont(out):
    """Trei canale: materia inelului (dungi lungi pe orizontală; shaderul o înfășoară în jurul găurii), praful și stelele."""
    from scipy.ndimage import gaussian_filter
    from zgomot import fbm, warp, step
    h = w = 512; wx = fbm((h, w), 4, 91, 4); d = sum(a * fbm((h, w), (k, 2), 92 + i, 5, .55) for i, (k, a) in enumerate(((9, .8), (22, .55), (48, .35)))); inel = step(-.75, .85, d + .25 * wx); fi = fbm((h, w), (30, 3), 97, 4, .5, True); inel = np.clip(inel * .8 + .35 * step(.55, .97, fi), 0, 1)
    praf = step(-.35, .62, warp(fbm((h, w), 4, 98, 7, .56), wx * 90, fbm((h, w), 4, 99, 5) * 90)); r = np.random.default_rng(12); st = np.zeros((h, w), np.float32)
    for n, s, p in ((900, .45, .40), (120, .62, .95), (12, .95, 2.6)): l = np.zeros((h, w), np.float32); l[r.integers(0, h, n), r.integers(0, w, n)] = r.random(n) ** 2 * .8 + .2; st += gaussian_filter(l, s, mode="wrap") * p * (2 * np.pi * s * s)
    Image.fromarray((np.clip(np.dstack([inel, praf, st]), 0, 1) * 255).astype(np.uint8)).save(f"{out}/orizont_cer.png")


if __name__ == "__main__":
    lumi.SORI["orizont"] = (((-1.8, 2.8, 2.6), 3.0, (1, .98, .94), .05), ((2.6, 1.6, .9), 1.7, (.62, .78, 1.0), .2), ((0, -3.0, .8), .6, (.45, .50, .8), .3)); lumi.orizont = orizont; os.makedirs(sys.argv[1], exist_ok=True); cer_orizont(sys.argv[1])
    if len(sys.argv) < 6: lumi.randeaza(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 2, int(sys.argv[4]) if len(sys.argv) > 4 else 24)
