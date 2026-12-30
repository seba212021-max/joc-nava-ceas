"""Decorul lumii 3, Forja Solară: aceeași foaie de 1024 × 1024 puncte, cu patru ferestre. Masca spune cât de topită este materia.
lumi3.py <iesire> forja [ss] [mostre]"""
from lumi import *
import lumi, random


def bazalt(name, a, b, seed, lava=1.0):
    """Rocă vulcanică: plăci negre, muchii prăfuite, iar în crăpături magmă."""
    n = N(name); o = n("ShaderNodeTexCoord").outputs["Object"]; v = n("ShaderNodeVectorMath", {0: n("ShaderNodeNewGeometry").outputs["Position"], 1: (seed, seed * .7, 0)}, operation="ADD").outputs[0]
    f = n("ShaderNodeTexNoise", {"Vector": v, "Scale": .55, "Detail": 9.0, "Roughness": .62}).outputs[0]; g = n("ShaderNodeTexNoise", {"Vector": v, "Scale": 3.4, "Detail": 7.0}).outputs[0]
    st = n("ShaderNodeVectorMath", {0: v, 1: n("ShaderNodeVectorMath", {0: n("ShaderNodeTexNoise", {"Vector": v, "Scale": 1.3, "Detail": 4.0}).outputs[1], "Scale": .8}, operation="SCALE").outputs[0]}, operation="ADD").outputs[0]
    e = n("ShaderNodeTexVoronoi", {"Vector": st, "Scale": .62}, feature="DISTANCE_TO_EDGE").outputs[0]; e2 = n("ShaderNodeTexVoronoi", {"Vector": st, "Scale": 1.9}, feature="DISTANCE_TO_EDGE").outputs[0]
    z = n.ramp(f, [(.42, 0.0), (.60, 1.0)]); fis = n.math("MULTIPLY", n.math("MAXIMUM", n.ramp(e, [(.0, 1.0), (.045, 0.0)]), n.math("MULTIPLY", n.ramp(e2, [(.0, .8), (.03, 0.0)]), n.ramp(f, [(.50, 0.0), (.62, 1.0)]))), n.math("MULTIPLY", z, lava)); aura = n.math("MULTIPLY", n.ramp(e, [(.0, 1.0), (.24, 0.0)]), n.math("MULTIPLY", z, lava))
    c = n.mix(n.ramp(f, [(.35, 0.0), (.68, 1.0)]), lin(a), lin(b)); c = n.mix(n.math("MULTIPLY", n.ramp(g, [(.42, 0.0), (.7, 1.0)]), .4), c, (.20, .17, .17, 1)); c = n.mix(aura, c, lin("#4a0f06")); c = n.mix(fis, c, lin("#ffae3a"))
    h = n.math("SUBTRACT", n.math("ADD", n.math("MULTIPLY", f, .8), n.math("MULTIPLY", g, .22)), n.math("MULTIPLY", n.ramp(e, [(.0, 1.0), (.10, 0.0)]), .5))
    em = n.math("ADD", n.math("MULTIPLY", fis, 1.5), n.math("MULTIPLY", aura, .10)); p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .72, "Normal": n("ShaderNodeBump", {"Height": h, "Strength": .95, "Distance": .22}).outputs[0], "Emission Color": n.mix(fis, lin("#ff3a0a"), lin("#ffb648")), "Emission Strength": em})
    n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": n.math("ADD", fis, n.math("MULTIPLY", aura, .35), clamp=True)}, aov_name="Metal"); return n.m


def magma(name="magma", scara=1.0, lung=(1, .28, 1)):
    """Metal topit care curge: vine albe-galbene între cruste întunecate."""
    n = N(name); v = n("ShaderNodeVectorMath", {0: n("ShaderNodeNewGeometry").outputs["Position"], 1: lung}, operation="MULTIPLY").outputs[0]
    f = n("ShaderNodeTexNoise", {"Vector": v, "Scale": 1.5 * scara, "Detail": 7.0, "Distortion": 1.6}).outputs[0]; e = n("ShaderNodeTexVoronoi", {"Vector": n("ShaderNodeVectorMath", {0: v, 1: n("ShaderNodeVectorMath", {0: n("ShaderNodeTexNoise", {"Vector": v, "Scale": 2.0 * scara}).outputs[1], "Scale": .7}, operation="SCALE").outputs[0]}, operation="ADD").outputs[0], "Scale": 1.7 * scara}, feature="DISTANCE_TO_EDGE").outputs[0]
    t = n.math("ADD", n.ramp(e, [(.0, .62), (.30, .0)]), n.math("MULTIPLY", n.math("SUBTRACT", f, .3), 1.0), clamp=True)
    c = n.ramp(t, [(.08, lin("#2a0603")), (.32, lin("#a81c05")), (.60, lin("#ff6a12")), (.92, lin("#ffe08a"))]); s = n("ShaderNodeEmission", {0: c, 1: 1.0}); n("ShaderNodeOutputMaterial", {0: s.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": n.math("ADD", .25, n.math("MULTIPLY", t, .75), clamp=True)}, aov_name="Metal"); return n.m


def otel(name, culoare, seed=0.0, jar=.0):
    """Oțel de rafinărie: tablă cu nituri și rosturi, funingine curgând în jos, încins spre margini."""
    n = N(name); o = n("ShaderNodeTexCoord").outputs["Object"]; po = n("ShaderNodeNewGeometry").outputs["Position"]; f = n("ShaderNodeTexNoise", {"Vector": n("ShaderNodeVectorMath", {0: po, 1: (2.4, .5, 1.0)}, operation="MULTIPLY").outputs[0], "Scale": 1.6, "Detail": 7.0}).outputs[0]
    g = n("ShaderNodeTexNoise", {"Vector": po, "Scale": 5.0, "Detail": 5.0}).outputs[0]; b = n("ShaderNodeTexBrick", {"Vector": n("ShaderNodeVectorMath", {0: po, 1: (seed, seed, 0)}, operation="ADD").outputs[0], "Scale": 1.0, "Mortar Size": .014, "Brick Width": 1.25, "Row Height": .62, "Color1": (.7, .7, .7, 1), "Color2": (1, 1, 1, 1)}); ge = n("ShaderNodeNewGeometry").outputs["Pointiness"]
    c = n.mix(n.math("MULTIPLY", n.ramp(f, [(.40, 0.0), (.68, 1.0)]), .75), lin(culoare), (.012, .009, .009, 1)); c = n.mix(n.math("MULTIPLY", n.ramp(g, [(.52, 0.0), (.70, 1.0)]), .5), c, lin("#5a2413")); c = n.mix(n.math("MULTIPLY", b.outputs["Fac"], .75), c, (.004, .003, .003, 1)); c = n.mix(n.math("MULTIPLY", n.ramp(ge, [(.52, 0.0), (.58, 1.0)]), .55), c, (.62, .52, .45, 1))
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Metallic": .75, "Roughness": n.math("ADD", .30, n.math("MULTIPLY", g, .28)), "Normal": n("ShaderNodeBump", {"Height": n.math("SUBTRACT", n.math("MULTIPLY", g, .15), b.outputs["Fac"]), "Strength": .5, "Distance": .05}).outputs[0], "Emission Color": lin("#ff4a10"), "Emission Strength": jar})
    n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .0}, aov_name="Metal"); return n.m


def lampa(name, c, p, masca=.8):
    n = N(name); n("ShaderNodeOutputMaterial", {0: n("ShaderNodeEmission", {0: lin(c), 1: p}).outputs[0]}); n("ShaderNodeOutputAOV", {"Value": masca}, aov_name="Metal"); return n.m


def teava(puncte, r, mat, m=20):
    """Țeavă printr-un șir de puncte, cu coturi rotunjite."""
    c = bpy.data.curves.new("t", "CURVE"); c.dimensions = "3D"; c.bevel_depth = r; c.bevel_resolution = 5; s = c.splines.new("POLY"); P = [Vector(q) for q in puncte]; Q = [P[0]]
    for i in range(1, len(P) - 1):
        a, b = (P[i - 1] - P[i]), (P[i + 1] - P[i]); k = min(r * 2.4, a.length * .45, b.length * .45); a, b = P[i] + a.normalized() * k, P[i] + b.normalized() * k; Q += [a.lerp(P[i], t).lerp(P[i].lerp(b, t), t) for t in (0, .2, .4, .6, .8, 1)]
    Q.append(P[-1]); s.points.add(len(Q) - 1)
    for q, p in zip(s.points, Q): q.co = (*p, 1)
    o = bpy.data.objects.new("t", c); bpy.context.collection.objects.link(o); c.materials.append(mat); bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o); o = bpy.data.objects.new("t", me); bpy.context.collection.objects.link(o)
    for p in me.polygons: p.use_smooth = True
    return o


def cilindru(x, y, z, r, h, mat, k=48, sus=None, ax="Z"):
    pr = [(0, .01), (0, r), (h - r * .12, r), (h, r * .86), (h, .01)]; return tube("c", pr, mat, None, (x, y, z), axis=ax, m=k, cap=True)


def placa(x, y, r, mat, rnd, z=-2.0, k=9, gros=1.2, lungit=1.0):
    """Placă de crustă ruptă, cu muchii tăiate."""
    a0 = rnd.random() * 6.3; P = [(r * rnd.uniform(.74, 1.12) * math.cos(a0 + i * 2 * math.pi / k), r * lungit * rnd.uniform(.74, 1.12) * math.sin(a0 + i * 2 * math.pi / k)) for i in range(k)]
    o = plate("p", P, -gros, 0, mat, None, bevel=.10 * min(1.5, r), top=.90); o.location = (x, y, z); o.rotation_euler = (rnd.uniform(-.16, .16), rnd.uniform(-.16, .16), 0); return o


def forja():
    r = random.Random(31); B = [bazalt("b0", "#0d0b0d", "#2b2426", 0), bazalt("b1", "#100c10", "#332628", 9), bazalt("b2", "#0b0c12", "#242531", 21, .7)]; mg = magma(); mg2 = magma("magma2", 1.5, (1, 1, 1))
    # fereastra 1 (0–16): țărmul de jar, plăci de crustă care plutesc pe marea topită
    for y, x, q in ((4, .4, 4.2), (14, 15.9, 3.6), (24, .9, 3.5), (34, 15.3, 4.3), (45, .2, 3.9), (56, 15.6, 3.8)):
        placa(x, y, q, r.choice(B), r, -2.2, 11, 2.0, r.uniform(.9, 1.4)); s = 1 if x < 8 else -1
        for _ in range(4): placa(x + s * r.uniform(1.2, 4.4), y + r.uniform(-4, 4), r.uniform(.45, 1.15), r.choice(B), r, r.uniform(-2.6, -1.6))
        for _ in range(3): asteroid("a", r.uniform(.5, 1.1), r.choice(B), (x - s * r.uniform(-.8, .8), y + r.uniform(-2.4, 2.4), -1.4), r)
    for _ in range(26): placa(r.uniform(3.4, 12.6), r.uniform(0, H), r.uniform(.12, .46), r.choice(B), r, -3, 7, .4)
    # fereastra 2 (16–32): rafinăria, coloane de țevi, rezervoare și pasarele
    M = [otel("o0", "#5b5058", 0), otel("o1", "#443c48", 3), otel("o2", "#6e5348", 7)]; lu, cald = lampa("lu", "#ffdca0", 2.4), lampa("cald", "#ff6a1c", 1.6); cupru = otel("cu", "#8a4a26", 5)
    for s, x0 in ((1, 16.0), (-1, 32.0)):
        for k, (dx, q) in enumerate(((.3, .62), (1.55, .42), (2.5, .28), (3.15, .17))): X = x0 + s * dx; teava([(X, -8, -2.6 + k * .1), (X, 72, -2.6 + k * .1)], q, M[k % 3] if k != 2 else cupru)
        for y in range(1, 64, 4): X = x0 + s * 1.6; tube("br", [(-.16, 1), (-.16, 1.2), (.16, 1.2), (.16, 1)], M[1], None, (x0 + s * .3, y + .7, -2.6), m=40); plate("suport", [(X - 1.9, y - .14), (X + 1.9, y - .14), (X + 1.9, y + .14), (X - 1.9, y + .14)], -2.2, -1.95, M[1], None, bevel=.04)
    for y, s, q in ((6, 1, 1.9), (17, -1, 2.3), (29, 1, 2.2), (39, -1, 1.7), (50, 1, 2.4), (60, -1, 2.0)):
        x = 24 - s * 7.1; cilindru(x, y, -2.2, q, 1.6, r.choice(M), 64); cilindru(x, y, -.6, q * .66, .3, cupru, 48); tube("gura", [(-.62, q * .34), (-.5, q * .46), (-.30, q * .46), (-.26, q * .36)], M[1], None, (x, y, -.1), axis="Z", m=40); cilindru(x, y, -.5, q * .35, .1, mg2, 40)
        for a in range(10): ball("nit", .07, (x + q * .84 * math.cos(a * .628), y + q * .84 * math.sin(a * .628), -.60), M[2])
        teava([(x + s * q * .7, y + q * .3, -1.6), (x + s * (q + 1.0), y + q * .3, -1.6), (x + s * (q + 1.0), y + 5.2, -1.6), (x - s * .4, y + 5.2, -1.6)], .24, cupru); teava([(x + s * q * .6, y - q * .5, -1.3), (x + s * (q + .55), y - q * .5, -1.3), (x + s * (q + .55), y - 3.6, -1.3), (x - s * 1, y - 3.6, -1.3)], .15, M[2])
        for a in (.2, .9): ball("lampa", .10, (x + s * (q + 1.0), y + 1 + a * 3, -1.30), lu)
    for y in (11, 34, 55):   # pasarele care trec peste gol, subțiri
        for d in (-.32, .32): teava([(15, y + d, -4.4), (33, y + d, -4.4)], .07, M[1])
        for k in range(24): teava([(16 + k * .7, y - .32, -4.4), (16.35 + k * .7, y + .32, -4.4)], .035, M[1])
        for x in (20.4, 27.6): ball("lampa", .09, (x, y, -4.2), cald)
    # fereastra 3 (32–48): canionul cascadelor, coloane hexagonale și lavă care curge printre ele
    for s in (1, -1):
        for k in range(0, 52):
            for j in range(6):
                y = k * 64 / 52 + (j % 2) * .615; x = 40 - s * (8.1 - j * 1.04 - .7 * math.sin(y * 2 * math.pi / 32 + s * 1.3) - .45 * math.sin(y * 2 * math.pi / 12.8)); h = 3.4 - j * .62 + r.uniform(-.55, .55)
                if j > 2 and r.random() < (.12, .35, .72)[j - 3]: continue
                o = plate("h", [(.70 * math.cos(math.pi / 3 * i), .70 * math.sin(math.pi / 3 * i)) for i in range(6)], -3, 0, B[(k + j) % 3], None, bevel=.06, top=.95); o.location = (x, y, -4.6 + h); o.rotation_euler = (0, 0, r.uniform(-.1, .1))
    for x, y0, y1, q in ((34.6, 2, 21, .55), (45.5, 13, 34, .62), (34.8, 36, 58, .60), (45.2, 47, 66, .50)):
        V, F = [], []; m = 60
        for i in range(m + 1): t = i / m; y = mix_(y1, y0, t); c = x + .55 * math.sin(y * .7) + .2 * math.sin(y * 1.9); w = q * (.7 + .5 * t + .15 * math.sin(y * 2.3)); V += [(c - w, y, -.9 - t * .8), (c - w * .4, y, -.7 - t * .8), (c + w * .4, y, -.7 - t * .8), (c + w, y, -.9 - t * .8)]
        for i in range(m): F += [(i * 4 + j, i * 4 + j + 1, i * 4 + j + 5, i * 4 + j + 4) for j in range(3)]
        add("curge", V, F, mg, None); ball("balta", 1.0, (V[-2][0], y0, -1.8), mg, None, (1.5, 1.0, .3))
        for d in (-.9, 0, .9): asteroid('cap', r.uniform(.8, 1.15), r.choice(B), (V[0][0] + .4 + d, y1 + r.uniform(-.1, .4), -.7), r)
    for _ in range(12): asteroid("a", r.uniform(.15, .5), r.choice(B), (r.uniform(36, 44), r.uniform(0, H), -4), r)
    # fereastra 4 (48–64): coroana stelei, bucle de foc și panourile unei sfere începute
    fir = [lampa("f0", "#ff7a1e", 1.15, 1), lampa("f1", "#ff3f12", .9, .9), lampa("f2", "#ffd488", 1.4, 1)]; pan = otel("pan", "#2b2734", 11); ram = otel("ram", "#8d6a3c", 13)
    for y, s, q in ((6, 1, 3.4), (22, -1, 4.0), (38, 1, 3.0), (52, -1, 3.8)):
        x = 56 - s * 7.2
        for k in range(16):
            a, b = r.uniform(.82, 1.12), r.uniform(.8, 1.15); d = r.uniform(-.25, .25); teava([(x + s * q * a * math.sin(t) * 1.15, y + q * b * math.cos(t) + d, -3.2 + 1.8 * math.sin(t) + .3 * d) for t in [i * math.pi / 26 for i in range(27)]], r.choice((.022, .035, .05, .08)), r.choice(fir))
    for y, s in ((14, 1), (30, -1), (45, 1), (61, -1)):   # panouri hexagonale, unele rupte
        for i in range(-1, 3):
            for j in range(-2, 3):
                x, yy = 56 - s * (8.0 - i * 1.62), y + j * 1.87 + (i % 2) * .935
                if r.random() < .16 + max(0, i) * .20: continue
                H6 = lambda q: [(q * math.cos(math.pi / 3 * t), q * math.sin(math.pi / 3 * t)) for t in range(6)]; e = (r.uniform(-.09, .09), r.uniform(-.09, .09), 0)
                for P, a, b, m, bv in ((H6(1.02), -.28, -.04, ram, .05), (H6(.88), -.08, .02, pan, .03)): o = plate("hx", P, a, b, m, None, bevel=bv); o.location = (x, yy, -2.0 - i * .12); o.rotation_euler = e
                if r.random() < .3: ball("lampa", .09, (x, yy, -1.95 - i * .12), lu)
        teava([(56 - s * 10, y + 1, -3), (56 - s * 4.4, y + r.uniform(-1, 1), -3.2)], .12, ram)
    for o in [o for o in bpy.context.scene.objects if o.type == "MESH"]:
        P = [o.matrix_world @ Vector(c) for c in o.bound_box]; x0, x1, y0, y1 = min(p.x for p in P), max(p.x for p in P), min(p.y for p in P), max(p.y for p in P)
        for dx, dy in ((dx, dy) for dx in (-W, 0, W) for dy in (-H, 0, H) if dx or dy):
            if x1 + dx > 0 and x0 + dx < W and y1 + dy > 0 and y0 + dy < H and y1 - y0 < 70: c = o.copy(); c.location.x += dx; c.location.y += dy; bpy.context.collection.objects.link(c)


def mix_(a, b, t): return a + (b - a) * t


def cer_forja(out):
    """Suprafața stelei, în trei canale: granulația, filamentele și petele mari. Shaderul le mișcă și le colorează."""
    from scipy.ndimage import gaussian_filter
    from zgomot import fbm, warp, step
    h, w = 512, 512; r = np.random.default_rng(5); q = r.random((190, 2)) * (h, w); y, x = np.mgrid[0:h, 0:w]; d = np.full((2, h, w), 1e9)
    wx, wy = fbm((h, w), 6, 21, 4) * 26, fbm((h, w), 6, 22, 4) * 26; Y, X = y + wy, x + wx
    for a, b in q: e = np.hypot((Y - a + h / 2) % h - h / 2, (X - b + w / 2) % w - w / 2); m = e < d[0]; d[1] = np.where(m, d[0], np.minimum(d[1], e)); d[0] = np.where(m, e, d[0])
    gr = step(0, 15, d[1] - d[0]) * .75 + .25 * step(-.5, .6, fbm((h, w), 12, 31, 5)); f = fbm((h, w), 5, 44, 6, .55, True); fi = step(.40, .98, warp(f, fbm((h, w), 5, 45, 3) * 70, fbm((h, w), 5, 46, 3) * 70)); p = step(-.45, .5, warp(fbm((h, w), 3, 57, 5), wx * 2, wy * 2))
    Image.fromarray((np.dstack([gaussian_filter(gr, .8, mode="wrap"), fi, p]) * 255).astype(np.uint8)).save(f"{out}/forja_cer.png")


if __name__ == "__main__":
    lumi.SORI["forja"] = (((-1.6, 2.4, 3.0), 2.6, (1, .80, .66), .05), ((.4, -3.0, .9), 3.4, (1, .36, .10), .25), ((3.0, 1.0, 1.2), .8, (.62, .45, 1.0), .3)); lumi.forja = forja; os.makedirs(sys.argv[1], exist_ok=True); cer_forja(sys.argv[1])
    if len(sys.argv) < 6: lumi.randeaza(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 2, int(sys.argv[4]) if len(sys.argv) > 4 else 24)
