"""Decorul lumii 4, Nebuloasa Vie: aceeași foaie de 1024 × 1024 puncte, cu patru ferestre. Masca spune cât luminează singură materia; shaderul o face să pulseze.
lumi4.py <iesire> nebula [ss] [mostre]"""
from lumi import *
from lumi3 import teava, mix_
import lumi, random


def carne(name, adanc, mijloc, varf, seed=0.0, vine=1.0, sticlos=0.0, pete=0.0):
    """Țesut viu: miez întunecat, margini prin care trece lumina, vine și pete care luminează. `sticlos` = cât se vede prin el."""
    n = N(name); po = n("ShaderNodeNewGeometry").outputs["Position"]; v = n("ShaderNodeVectorMath", {0: po, 1: (seed, seed * .7, 0)}, operation="ADD").outputs[0]
    f = n("ShaderNodeTexNoise", {"Vector": v, "Scale": .9, "Detail": 7.0, "Roughness": .58, "Distortion": .7}).outputs[0]; g = n("ShaderNodeTexNoise", {"Vector": v, "Scale": 5.5, "Detail": 5.0}).outputs[0]; fa = n("ShaderNodeLayerWeight", {0: .42}).outputs["Facing"]
    w = n("ShaderNodeVectorMath", {0: v, 1: n("ShaderNodeVectorMath", {0: n("ShaderNodeTexNoise", {"Vector": v, "Scale": 1.7, "Detail": 3.0}).outputs[1], "Scale": .9}, operation="SCALE").outputs[0]}, operation="ADD").outputs[0]
    e = n("ShaderNodeTexVoronoi", {"Vector": w, "Scale": 1.15}, feature="DISTANCE_TO_EDGE").outputs[0]; vi = n.math("MULTIPLY", n.math("MULTIPLY", n.ramp(e, [(.0, 1.0), (.022, .35), (.07, 0.0)]), n.ramp(f, [(.50, 0.0), (.70, 1.0)])), vine)
    d = n("ShaderNodeTexVoronoi", {"Vector": v, "Scale": 2.6}, feature="F1").outputs[0]; pt = n.math("MULTIPLY", n.ramp(d, [(.10, 1.0), (.17, 0.0)]), pete)
    aprins = n.math("ADD", vi, pt, clamp=True); c = n.ramp(n.math("ADD", n.math("MULTIPLY", f, .75), n.math("MULTIPLY", fa, .55)), [(.25, lin(adanc)), (.62, lin(mijloc)), (1.0, lin(varf))]); c = n.mix(n.math("MULTIPLY", n.ramp(g, [(.40, 1.0), (.62, 0.0)]), .45), c, lin(adanc))
    em = n.math("ADD", n.math("MULTIPLY", n.math("POWER", fa, 2.2), .40), n.math("MULTIPLY", aprins, 1.05)); h = n.math("ADD", n.math("MULTIPLY", f, .7), n.math("ADD", n.math("MULTIPLY", g, .22), n.math("MULTIPLY", n.ramp(e, [(.0, .5), (.12, 0.0)]), vine)))
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .34, "Coat Weight": .55, "Coat Roughness": .16, "Normal": n("ShaderNodeBump", {"Height": h, "Strength": .7, "Distance": .16}).outputs[0], "Emission Color": n.mix(n.math("MULTIPLY", aprins, .35), lin(varf), lin("#f0fffb")), "Emission Strength": em}); o = p.outputs[0]
    if sticlos: o = n("ShaderNodeMixShader", {0: n.math("ADD", 1 - sticlos, n.math("ADD", n.math("MULTIPLY", fa, .75), n.math("MULTIPLY", aprins, .6)), clamp=True), 1: n("ShaderNodeBsdfTransparent").outputs[0], 2: o}).outputs[0]
    n("ShaderNodeOutputMaterial", {0: o}); n("ShaderNodeOutputAOV", {"Value": n.math("ADD", aprins, n.math("MULTIPLY", n.math("POWER", fa, 2.0), .30), clamp=True)}, aov_name="Metal"); return n.m


def licar(name, c, p, masca=1.0):
    n = N(name); fa = n("ShaderNodeLayerWeight", {0: .5}).outputs["Facing"]; f = n("ShaderNodeTexNoise", {"Vector": n("ShaderNodeNewGeometry").outputs["Position"], "Scale": 1.5, "Detail": 6.0, "Distortion": 2.2}).outputs[0]
    e = n("ShaderNodeEmission", {0: n.mix(n.math("ADD", n.math("MULTIPLY", fa, .5), n.ramp(f, [(.40, .62), (.58, .18)]), clamp=True), lin("#f2fffb"), lin(c)), 1: n.math("MULTIPLY", n.ramp(f, [(.34, .55), (.60, 1.15)]), p)}); n("ShaderNodeOutputMaterial", {0: e.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": masca}, aov_name="Metal"); return n.m


def fir(puncte, r0, r1, mat, forma=1.0):
    """Tentacul: un șir de puncte, gros la rădăcină și subțire la vârf."""
    c = bpy.data.curves.new("f", "CURVE"); c.dimensions = "3D"; c.bevel_depth = 1.0; c.bevel_resolution = 4; s = c.splines.new("NURBS"); s.points.add(len(puncte) - 1); s.use_endpoint_u = True; s.order_u = 4; s.resolution_u = 5
    for i, (q, p) in enumerate(zip(s.points, puncte)): q.co = (*p, 1); q.radius = mix_(r0, r1, (i / (len(puncte) - 1)) ** forma)
    o = bpy.data.objects.new("f", c); bpy.context.collection.objects.link(o); c.materials.append(mat); bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o); o = bpy.data.objects.new("f", me); bpy.context.collection.objects.link(o)
    for p in me.polygons: p.use_smooth = True
    return o


def meduza(x, y, z, q, m, lu, r, ung=0.0):
    """Clopot translucid, cu coaste și buza ondulată; tentaculele îi curg în urmă."""
    k, inele = 64, 14; V, F = [], []
    for j in range(inele + 1):
        t = j / inele; a = t * math.pi * .56; rr = math.sin(a) * (1 + .05 * t); zz = math.cos(a) * .82
        for i in range(k): u = 2 * math.pi * i / k; w = 1 + (.045 * math.cos(u * 12) * t * t) + (.05 * math.sin(u * 6 + 1) * max(0, t - .8) * 5); V.append((rr * w * math.cos(u), rr * w * math.sin(u), zz))
    for j in range(inele): F += [(j * k + i, j * k + (i + 1) % k, (j + 1) * k + (i + 1) % k, (j + 1) * k + i) for i in range(k)]
    F.append(tuple(range(k))[::-1]); o = add("clopot", V, F, m, None); o.scale = (q, q * .92, q * .8); o.location = (x, y, z); o.rotation_euler = (.55, .1, ung)
    ball("miez", q * .30, (x, y - q * .12, z + q * .25), lu)
    for i in range(4): a = i * math.pi / 2 + .6 + ung; ball("organ", q * .15, (x + q * .42 * math.cos(a), y + q * .38 * math.sin(a), z + q * .5), lu)
    dx, dy = -math.sin(-ung), -math.cos(ung)
    for i in range(9):
        s = (i - 4) / 4; px, py = -dy, dx; L = q * r.uniform(1.8, 3.6); f0 = r.uniform(0, 6)
        fir([(x + px * s * q * .8 + dx * L * t + px * math.sin(t * 6 + f0) * q * .16 * t, y + py * s * q * .8 + dy * L * t + py * math.sin(t * 6 + f0) * q * .16 * t, z - .3 - t * .5) for t in [k / 9 for k in range(10)]], q * (.075 if i % 2 else .045), q * .012, m if i % 2 else lu)


def coral(p, d, L, g, ad, mat, lu, r, z):
    """Ramură care se tot împarte; vârfurile sunt lămpi."""
    e = (p[0] + d[0] * L, p[1] + d[1] * L, z + (3 - ad) * .22); m = ((p[0] + e[0]) / 2 + r.uniform(-.12, .12) * L, (p[1] + e[1]) / 2 + r.uniform(-.12, .12) * L, (p[2] + e[2]) / 2); fir([p, m, e], g, g * .72, mat)
    if ad == 0: ball("varf", g * 1.55, e, lu); return
    for s in (-1, 1) if r.random() < .8 or ad > 2 else (r.choice((-1, 1)),):
        a = s * r.uniform(.30, .62); q = (d[0] * math.cos(a) - d[1] * math.sin(a), d[0] * math.sin(a) + d[1] * math.cos(a)); coral(e, q, L * r.uniform(.68, .86), g * .72, ad - 1, mat, lu, r, z)


def nebula():
    r = random.Random(47); lt, lv, lg = licar("lt", "#16cfc0", .95), licar("lv", "#9a4cff", 1.05), licar("lg", "#4ee88c", .9)
    A = [carne("c0", "#0c0626", "#3a1c86", "#a07bff", 0, .7), carne("c1", "#041a2c", "#0f5a78", "#54e8e0", 9, .8), carne("c2", "#160420", "#5a1c78", "#d683ff", 21, .6)]; P = [carne("p0", "#0d0830", "#33207e", "#8f8cff", 5, .2, 0, 1.0), carne("p1", "#03182a", "#0c4a6a", "#48dccc", 13, .2, 0, 1.0)]
    J = [carne("j0", "#1a0d4a", "#5636c0", "#c3a6ff", 3, .5, .72), carne("j1", "#06304a", "#1690a8", "#a4fff2", 17, .5, .72)]
    def nor(x, y, q, mat, z=-3.0, n=16, s=1):   # perne de gaz încolăcite, tot mai mici spre margine
        for i in range(n): a, b = r.uniform(0, 6.3), r.random() ** .6; k = q * (1.05 - .72 * b) * r.uniform(.45, .62); ball("nor", k, (x + q * b * math.cos(a), y + q * 1.2 * b * math.sin(a), z + r.uniform(-.4, .4) - b * .6), r.choice(mat), None, (1, 1, .7))
    # fereastra 1 (0–16): câmpul de spori, nori moi pe margini și meduze care plutesc
    for y, x, q in ((3, 1.0, 3.3), (14, 15.2, 3.1), (26, .8, 3.0), (37, 15.0, 3.5), (48, .7, 3.2), (59, 15.2, 2.8)):
        nor(x, y, q, A[:2] if r.random() < .5 else [A[0], A[2]]); s = 1 if x < 8 else -1
        for _ in range(7): ball("spor", r.uniform(.10, .30), (x + s * r.uniform(2.2, 5.0), y + r.uniform(-4, 4), r.uniform(-3, -1.6)), r.choice([lt, lv, P[0], P[1]]))
    for x, y, q, a, m, l in ((4.2, 10, 1.7, .35, J[1], lt), (12.0, 23, 2.1, -.4, J[0], lv), (4.0, 34, 1.35, .2, J[0], lv), (12.2, 47.5, 1.8, -.25, J[1], lt), (4.4, 57, 1.45, .5, J[0], lg)): meduza(x, y, -1.8, q, m, l, r, a)
    # fereastra 2 (16–32): reciful de lanterne
    for y in range(2, 64, 7):
        for s, x in ((1, 15.6), (-1, 32.4)):
            yy = y + r.uniform(-1.6, 1.6); nor(x - s * .2, yy, 2.3, [r.choice(P), r.choice(A)], -3.4, 14); m = r.choice(A)
            for _ in range(2): a = r.uniform(-.6, .7); coral((x + s * .6, yy + r.uniform(-1.4, 1.4), -2.6), (s * math.cos(a), math.sin(a)), r.uniform(1.25, 1.75), .26, 4, m, r.choice([lt, lt, lg, lv]), r, r.uniform(-2.6, -1.8))
            for _ in range(5):   # bureți tubulari, cu gura aprinsă
                bx, by, q = x + s * r.uniform(.8, 3.0), yy + r.uniform(-3, 3), r.uniform(.22, .50); tube("burete", [(-.9, q * .7), (0, q), (.05, q * .8), (-.25, q * .55)], r.choice(P), None, (bx, by, -2.2), axis="Z", m=28); ball("gura", q * .52, (bx, by, -2.45), r.choice([lt, lg]), None, (1, 1, .4))
    # fereastra 3 (32–48): tentacule uriașe care se împletesc, cu ventuze luminoase
    for k in range(9):
        s = 1 if k % 2 else -1; x0 = 40 - s * r.uniform(5.6, 8.2); f0 = 2 * math.pi * k / 9; am = r.uniform(.8, 1.7); g = r.uniform(.55, 1.15); m = r.choice(A); nn = r.choice((1, 2)); C = lambda y: x0 + am * math.sin(y * 2 * math.pi * nn / 64 + f0) + .5 * math.sin(y * 2 * math.pi * 3 / 64 + f0 * 2); Z = lambda y: -3.2 + .8 * math.sin(y * 2 * math.pi * 2 / 64 + f0 * 3)
        teava([(C(y), y, Z(y)) for y in [-6 + 76 * i / 90 for i in range(91)]], g, m)
        for i in range(43):
            y = i * 64 / 43; q = g * r.uniform(.13, .24); u = s * (.30 + .5 * (i % 2)); X, Y = C(y) + u * g, Z(y) + g * math.sqrt(1 - u * u)
            tube("ventuza", [(-.3 * q, q), (.35 * q, q * 1.05), (.45 * q, q * .8), (.1 * q, q * .55)], m, None, (X, y, Y), axis="Z", m=20); ball("lumina", q * .55, (X, y, Y), lt if k % 3 else lv, None, (1, 1, .5))
    for y, s, q in ((8, 1, 5.4), (24, -1, 6.2), (41, 1, 5.8), (56, -1, 5.2)):   # vârfuri care se răsucesc spre mijloc
        x = 40 - s * 8.6; T = [i / 22 for i in range(23)]; R = q * .30
        drum = [(x + s * q * 1.05 * (t / .6), y + 1.6 * math.sin(t / .6 * 2.6), -1.9) if t < .6 else (x + s * q * 1.05 + s * R * (1 - (t - .6) * 1.7) * math.sin((t - .6) * 13), y + 1.6 * math.sin(2.6) - R + R * (1 - (t - .6) * 1.7) * math.cos((t - .6) * 13), -1.9 + (t - .6) * 1.2) for t in T]; fir(drum, .95, .09, r.choice(A), .75)
        for i in range(2, 21): g = mix_(.95, .09, T[i] ** .75); ball("v", g * .20, (drum[i][0], drum[i][1] + g * .35, drum[i][2] + g * .86), lv if i % 3 else lt, None, (1, 1, .5))
    # fereastra 4 (48–64): inima, coaste arcuite și celule mari cu nucleu
    os_ = carne("os", "#1c1236", "#6a58a8", "#e6dcff", 31, .25)
    for i in range(16):
        y = i * 4 + 1; s = 1 if i % 2 else -1; q = r.uniform(5.0, 6.4); fir([(56 - s * (9.0 - q * math.sin(t * 1.75)), y - 2.6 * t * t + .6, -3.4 + 2.2 * math.sin(t * 2.6)) for t in [k / 10 for k in range(11)]], .52, .07, os_, 1.2)
    for y, s, q in ((5, -1, 2.3), (15, 1, 1.7), (25, -1, 1.9), (35, 1, 2.5), (46, -1, 1.8), (57, 1, 2.1)):
        x = 56 - s * r.uniform(5.7, 6.7); ball("celula", q, (x, y, -2.8), r.choice(J), None, (1, 1.12, .7)); ball("nucleu", q * .40, (x + s * .3, y, -2.5), r.choice([lv, lt]), None, (1, 1.2, .7))
        for _ in range(9): a = r.uniform(0, 6.3); ball("mic", q * r.uniform(.10, .26), (x + q * 1.05 * math.cos(a), y + q * 1.15 * math.sin(a), -2.2), r.choice(J + P + [lt]))
        for _ in range(4): a = r.uniform(-1, 1); fir([(x + s * (q * .7 + t * 2.6), y + a * q * .6 + t * a * 2.4 + .4 * math.sin(t * 5 + a * 7), -2.9) for t in [k / 7 for k in range(8)]], .13, .02, A[2])
    for o in [o for o in bpy.context.scene.objects if o.type == "MESH"]:
        Q = [o.matrix_world @ Vector(c) for c in o.bound_box]; x0, x1, y0, y1 = min(p.x for p in Q), max(p.x for p in Q), min(p.y for p in Q), max(p.y for p in Q)
        for dx, dy in ((dx, dy) for dx in (-W, 0, W) for dy in (-H, 0, H) if dx or dy):
            if x1 + dx > 0 and x0 + dx < W and y1 + dy > 0 and y0 + dy < H and y1 - y0 < 70: c = o.copy(); c.location.x += dx; c.location.y += dy; bpy.context.collection.objects.link(c)


def cer_nebula(out):
    """Gazul nebuloasei, în trei canale: norii mari, fibrele luminoase și stelele. Shaderul le mișcă, le colorează și din aceleași canale face ceața din luptă."""
    from scipy.ndimage import gaussian_filter
    from zgomot import fbm, warp, step
    h, w = 512, 512; wx, wy = fbm((h, w), 4, 71, 5), fbm((h, w), 4, 72, 5); nor = step(-.42, .55, warp(fbm((h, w), 4, 73, 7, .56), wx * 95, wy * 95)); e = step(.38, .97, warp(fbm((h, w), 4, 74, 6, .55, True), wy * 120, wx * 120)); e2 = step(.45, .98, warp(fbm((h, w), 7, 75, 5, .55, True), wx * 60, -wy * 60)); fi = np.clip(e * .8 + e2 * .45 * nor, 0, 1)
    r = np.random.default_rng(8); st = np.zeros((h, w), np.float32)
    for n, s, p in ((620, .45, .35), (90, .62, .9), (9, .95, 2.4)): l = np.zeros((h, w), np.float32); l[r.integers(0, h, n), r.integers(0, w, n)] = r.random(n) ** 2 * .8 + .2; st += gaussian_filter(l, s, mode="wrap") * p * (2 * np.pi * s * s)
    Image.fromarray((np.clip(np.dstack([nor, fi, st * (1 - .75 * nor)]), 0, 1) * 255).astype(np.uint8)).save(f"{out}/nebula_cer.png")


if __name__ == "__main__":
    lumi.SORI["nebula"] = (((-2.2, 2.4, 2.6), 2.4, (.74, .80, 1.0), .08), ((2.8, -1.4, 1.0), 2.2, (.62, .28, 1.0), .3), ((-1.4, -2.6, .7), 1.6, (.10, .95, .88), .3)); lumi.nebula = nebula; os.makedirs(sys.argv[1], exist_ok=True); cer_nebula(sys.argv[1])
    if len(sys.argv) < 6: lumi.randeaza(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 2, int(sys.argv[4]) if len(sys.argv) > 4 else 24)
