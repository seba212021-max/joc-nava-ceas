"""Decorul lumilor 2–5: o foaie mare care se repetă fără cusătură pe ambele axe, cu normale și mască de material.
lumi.py <iesire> centura [ss] [mostre]   Foaia are 1024 × 1024 puncte (2048 × 2048 px): patru ferestre de câte 256, una pentru fiecare zonă. Shaderul `centura` o folosește pentru două straturi, la scări diferite."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
from kit import *
from PIL import Image

W, H = 64.0, 64.0
SORI = {}   # luminile altor lumi, după nume


def stanca(name, a, b, seed):
    """Piatră veche: cratere, praf în adâncituri, vine reci de mineral."""
    n = N(name); o = n("ShaderNodeTexCoord").outputs["Object"]
    v = n("ShaderNodeVectorMath", {0: o, 1: (seed, seed * .7, 0)}, operation="ADD").outputs[0]
    f = n("ShaderNodeTexNoise", {"Vector": v, "Scale": 1.6, "Detail": 9.0, "Roughness": .62}).outputs[0]; g = n("ShaderNodeTexNoise", {"Vector": v, "Scale": 9.0, "Detail": 6.0}).outputs[0]
    vo = n("ShaderNodeTexVoronoi", {"Vector": v, "Scale": 1.9}, feature="SMOOTH_F1").outputs[0]; cr = n.ramp(vo, [(.08, 0.0), (.30, 1.0)])
    vn = n("ShaderNodeTexVoronoi", {"Vector": v, "Scale": 1.1}, feature="DISTANCE_TO_EDGE").outputs[0]; vina = n.math("MULTIPLY", n.ramp(vn, [(.0, 1.0), (.016, 0.0)]), n.ramp(f, [(.53, 0.0), (.62, 1.0)]))
    c = n.mix(n.ramp(f, [(.35, 0.0), (.68, 1.0)]), lin(a), lin(b)); c = n.mix(n.math("MULTIPLY", n.ramp(g, [(.4, 0.0), (.7, 1.0)]), .35), c, (.30, .31, .36, 1)); c = n.mix(n.math("MULTIPLY", n.math("SUBTRACT", 1.0, cr), .55), c, (.006, .007, .012, 1)); c = n.mix(vina, c, lin("#3fc9d8"))
    h = n.math("ADD", n.math("MULTIPLY", f, .9), n.math("ADD", n.math("MULTIPLY", cr, .5), n.math("MULTIPLY", g, .16)))
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .82, "Normal": n("ShaderNodeBump", {"Height": h, "Strength": .9, "Distance": .16}).outputs[0], "Emission Color": lin("#3fe0ea"), "Emission Strength": n.math("MULTIPLY", vina, .5)})
    n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .02}, aov_name="Metal"); return n.m


def sticla(name, adanc, mijloc, varf, seed=0.0):
    """Cristal: miez întunecat, vârf luminos, straturi de creștere și fisuri interioare; masca din AOV îi spune shaderului să refracte."""
    n = N(name); o = n("ShaderNodeTexCoord").outputs["Object"]; z = n("ShaderNodeSeparateXYZ", {0: o}).outputs[2]
    f = n("ShaderNodeTexNoise", {"Vector": n("ShaderNodeVectorMath", {0: o, 1: (3.0, 3.0, .55)}, operation="MULTIPLY").outputs[0], "Scale": 1.4, "Detail": 5.0, "Distortion": .8}).outputs[0]
    st = n("ShaderNodeTexWave", {"Vector": o, "Scale": .8, "Distortion": 2.2, "Detail": 2.0}, bands_direction="Z").outputs[1]; fa = n("ShaderNodeLayerWeight", {0: .4}).outputs["Facing"]
    fis = n.ramp(n("ShaderNodeTexVoronoi", {"Vector": o, "Scale": 2.6}, feature="DISTANCE_TO_EDGE").outputs[0], [(.0, 1.0), (.016, 0.0)])
    t = n.math("ADD", n.math("MULTIPLY", z, .62), n.math("ADD", n.math("MULTIPLY", n.math("SUBTRACT", f, .5), .9), n.math("MULTIPLY", st, .10)))
    c = n.ramp(t, [(.12, lin(adanc)), (.62, lin(mijloc)), (1.0, lin(varf))]); c = n.mix(n.math("MULTIPLY", fa, .38), c, lin(varf)); c = n.mix(n.math("MULTIPLY", n.math("MULTIPLY", fis, n.ramp(f, [(.46, 0.0), (.62, 1.0)])), .38), c, (.9, .97, 1, 1))
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .07, "Metallic": .25, "Coat Weight": 1.0, "Coat Roughness": .03, "Emission Color": c, "Emission Strength": n.math("ADD", .10, n.math("MULTIPLY", n.ramp(t, [(.35, 0.0), (1.0, 1.0)]), .45))})
    n("ShaderNodeOutputMaterial", {0: p.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": n.math("SUBTRACT", 1.0, n.math("MULTIPLY", fis, .4))}, aov_name="Metal"); return n.m


def prisma(name, r, L, mat, at, dir_, rnd, rot=0.0):
    """Un cristal cu șase fețe neegale, puțin conic, cu vârful tăiat oblic."""
    k = 6; a0 = rnd.uniform(0, 1); u = [2 * math.pi * (i + a0 + rnd.uniform(-.16, .16)) / k for i in range(k)]; q = [rnd.uniform(.82, 1.12) for _ in range(k)]
    inel = lambda z, s: [(r * s * q[i] * math.cos(u[i]), r * s * q[i] * math.sin(u[i]), z) for i in range(k)]
    ox, oy = rnd.uniform(-.3, .3) * r, rnd.uniform(-.3, .3) * r; V = inel(-.25 * L, .72) + inel(.62 * L, 1.0) + [(x * .30 + ox, y * .30 + oy, z + rnd.uniform(-.05, .05) * L) for x, y, z in inel(.94 * L, 1.0)] + [(ox, oy, L)]
    F = [tuple(range(k))[::-1]] + [(j * k + i, j * k + (i + 1) % k, (j + 1) * k + (i + 1) % k, (j + 1) * k + i) for j in range(2) for i in range(k)] + [(2 * k + i, 2 * k + (i + 1) % k, 3 * k) for i in range(k)]
    # coordonatele obiectului merg 0…1 pe lungime, ca vârful să fie mereu luminos
    o = add(name, [(x, y, z / L) for x, y, z in V], F, mat, smooth=False, bevel=0); o.scale = (1, 1, L); o.location = at; o.rotation_euler = Vector(dir_).to_track_quat("Z", "Y").to_euler()
    return o


def asteroid(name, r, mat, at, rnd, lungit=1.0):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=6 if r > 1 else 5, radius=1.0); from mathutils import noise as nz
    s = Vector((rnd.uniform(-50, 50), rnd.uniform(-50, 50), rnd.uniform(-50, 50))); C = [(Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, 1))).normalized(), rnd.uniform(.14, .46)) for _ in range(9)]
    for v in bm.verts:
        d = v.co.normalized(); k = 1 + .34 * nz.noise(d * 1.1 + s) + .16 * nz.noise(d * 2.7 + s) + .05 * nz.noise(d * 7 + s)
        for c, w in C:
            a = d.angle(c) / w
            if a < 1.35: k += -.13 * w * 2 * max(0, 1 - a * a) + .05 * w * 2 * math.exp(-((a - 1) / .16) ** 2)
        v.co = d * k
    m = bpy.data.meshes.new(name); bm.to_mesh(m); bm.free(); o = bpy.data.objects.new(name, m); bpy.context.collection.objects.link(o); o.data.materials.append(mat); o.location = at; o.scale = (r, r * lungit, r * .8); o.rotation_euler = (0, 0, rnd.uniform(0, 6.3))
    for p in m.polygons: p.use_smooth = True
    return o


def ciorchine(at, spre, r, L, n, mats_, rnd, desfacut=.75):
    """Cristale care cresc din același loc: unul mare și altele mai mici, desfăcute în evantai."""
    s = Vector(spre).normalized()
    for i in range(n):
        k = 1.0 if i == 0 else rnd.uniform(.35, .8); d = (s + Vector((rnd.gauss(0, 1), rnd.gauss(0, 1), rnd.gauss(0, .7))) * (0 if i == 0 else desfacut * .5)).normalized()
        prisma("k", r * k * rnd.uniform(.85, 1.1), L * k, mats_[i % len(mats_)] if rnd.random() < .75 else rnd.choice(mats_), Vector(at) + Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0)) * r * (.2 if i == 0 else 1.1), d, rnd)


def centura():
    import random
    r = random.Random(11); P = [stanca("s0", "#15161f", "#4b4a58", 0), stanca("s1", "#101623", "#39465c", 9), stanca("s2", "#1a1420", "#4d4058", 21)]
    turc = [sticla("g0", "#032a3c", "#0f8fb0", "#b8fbff"), sticla("g1", "#06224c", "#2a74d8", "#cfe6ff")]; viol = [sticla("g2", "#1c0c4a", "#6b45d6", "#e2d4ff"), sticla("g3", "#0c1650", "#4a5ce0", "#d5dcff")]; verde = [sticla("g4", "#033a34", "#16a98c", "#d2ffe9")]
    # fereastra 1 (0–16): centura deschisă, stânci mari pe margini și praf de pietre
    for y, x, q in ((5, 1.0, 3.2), (15, 15.4, 2.7), (26, .4, 2.6), (36, 15.0, 3.4), (47, 1.4, 3.0), (57, 15.6, 2.4)):
        asteroid("a", q, r.choice(P), (x, y, -2.5), r, r.uniform(.8, 1.35)); s = 1 if x < 8 else -1; ciorchine((x + s * q * .55, y + r.uniform(-1, 1), -.8), (s, r.uniform(-.5, .8), .9), .42, r.uniform(2.2, 3.2), 5, turc if r.random() < .6 else viol, r)
    for _ in range(34):
        x, y = r.uniform(0, 16), r.uniform(0, H); q = r.uniform(.12, .5) * (1.7 if abs(x - 8) > 4.5 else 1); asteroid("m", q, r.choice(P), (x, y, r.uniform(-4, -3)), r, r.uniform(.7, 1.4))
    # fereastra 2 (16–32): canionul de cristal
    for y in range(3, 64, 6):
        for s, x in ((1, 16.8), (-1, 31.2)):
            yy = y + r.uniform(-2, 2); q = r.uniform(1.7, 2.6); asteroid("b", q, r.choice(P), (x - s * .9, yy, -2.8), r, 1.3)
            ciorchine((x + s * .5, yy + r.uniform(-1.4, 1.4), -1.4), (s * 1.0, r.uniform(-.7, .9), .75), r.uniform(.55, .95), r.uniform(3.0, 5.2), 8, r.choice([viol, viol, viol + turc]), r)
    for _ in range(22):
        x, y = r.uniform(18, 30), r.uniform(0, H); prisma("c", r.uniform(.07, .2), r.uniform(.4, 1.1), r.choice(turc + viol), (x, y, r.uniform(-4, -2)), (r.gauss(0, 1), r.gauss(0, 1), r.uniform(.1, .8)), r)
    # fereastra 3 (32–48): geoda, pereți căptușiți des cu cristale scurte, verzi și aurii-albe, din care ies câteva coloane uriașe
    aur = [sticla("g5", "#0c3a22", "#6fc27a", "#fbffd8"), sticla("g6", "#04403a", "#22b89a", "#dcfff2")] + verde
    for k in range(150):
        s = 1 if k % 2 else -1; y = (k + r.random()) * H / 150; x = 40 - s * (6.2 + 1.5 * math.sin(y * 2 * math.pi / 32 + s) + r.uniform(-.5, 1.6)); L = r.uniform(.9, 2.3)
        prisma("w", r.uniform(.26, .55), L, r.choice(aur), (x, y, r.uniform(-2.4, -1)), (s, r.gauss(0, .45), r.uniform(.5, 1.6)), r)
    for y in range(4, 64, 10):
        for s in (1, -1): asteroid("d", 2.4, r.choice(P), (40 - s * 8.6, y + r.uniform(-2, 2), -4.5), r, 2.1)
    for y, s in ((9, 1), (30, -1), (52, 1)): prisma("u", .95, 7.4, r.choice(aur), (40 - s * 8.2, y, -2.4), (s, r.uniform(-.5, .5), .55), r)
    # fereastra 4 (48–64): inima spartă, așchii uriașe care plutesc desprinse, mărunțite spre mijloc
    for y in range(2, 64, 5):
        for s in (1, -1):
            x = 56 - s * r.uniform(5.0, 8.2); d = (s * r.uniform(.3, 1), r.gauss(0, .8), r.uniform(.1, .7)); prisma("h", r.uniform(.55, 1.25), r.uniform(2.6, 5.4), r.choice(viol + turc[1:]), (x - s * 1.4, y + r.uniform(-2, 2), r.uniform(-4, -2)), d, r)
            for _ in range(5): prisma("i", r.uniform(.08, .3), r.uniform(.3, 1.3), r.choice(viol + turc), (x + s * r.uniform(-1, 4), y + r.uniform(-2.5, 2.5), r.uniform(-3, -1)), (r.gauss(0, 1), r.gauss(0, 1), r.uniform(0, 1)), r)
    # marginile: ce trece de foaie se vede și pe partea cealaltă
    for o in [o for o in bpy.context.scene.objects if o.type == "MESH"]:
        x, y = o.location.x, o.location.y
        for dx, dy in ((dx, dy) for dx in (-W, 0, W) for dy in (-H, 0, H) if dx or dy):
            if -7 < x + dx < W + 7 and -7 < y + dy < H + 7: c = o.copy(); c.location.x += dx; c.location.y += dy; bpy.context.collection.objects.link(c)


def cristal(k, n=12):
    """Cristalul din luptă: un romb înalt cu șase fețe, exact forma pe care o reflectă regulile (18 × 48 puncte), cu o centură de cioburi mici."""
    n1 = N("coaja"); o = n1("ShaderNodeTexCoord").outputs["Object"]; z = n1.math("ABSOLUTE", n1("ShaderNodeSeparateXYZ", {0: o}).outputs[2]); fa = n1("ShaderNodeLayerWeight", {0: .45}).outputs["Facing"]
    f = n1("ShaderNodeTexNoise", {"Vector": n1("ShaderNodeVectorMath", {0: o, 1: (2.2, 2.2, 1.1)}, operation="MULTIPLY").outputs[0], "Scale": 2.4, "Detail": 5.0, "Distortion": 1.1}).outputs[0]
    c = n1.ramp(n1.math("ADD", n1.math("MULTIPLY", z, .75), n1.math("MULTIPLY", n1.math("SUBTRACT", f, .5), 1.1)), [(0, lin("#0b3fb4")), (.45, lin("#28a6e8")), (.95, lin("#e6fbff"))])
    p = n1("ShaderNodeBsdfPrincipled", {"Base Color": c, "Roughness": .26, "Metallic": .2, "Coat Weight": .5, "Coat Roughness": .18, "Emission Color": c, "Emission Strength": .20})
    fac = n1.math("ADD", n1.math("MULTIPLY", fa, .55), n1.math("ADD", .34, n1.math("MULTIPLY", n1.ramp(f, [(.45, 0.0), (.7, 1.0)]), .30)), clamp=True)
    n1("ShaderNodeOutputMaterial", {0: n1("ShaderNodeMixShader", {0: fac, 1: n1("ShaderNodeBsdfTransparent").outputs[0], 2: p.outputs[0]}).outputs[0]}); n1("ShaderNodeOutputAOV", {"Value": .9}, aov_name="Metal"); m = n1.m
    n2 = N("miez"); z = n2.math("ABSOLUTE", n2("ShaderNodeSeparateXYZ", {0: n2("ShaderNodeTexCoord").outputs["Object"]}).outputs[2]); fa = n2("ShaderNodeLayerWeight", {0: .3}).outputs["Facing"]
    e = n2("ShaderNodeEmission", {0: n2.ramp(n2.math("ADD", z, n2.math("MULTIPLY", fa, .5)), [(0, lin("#f4ffff")), (.35, lin("#7fe6ff")), (.9, lin("#2a6cf0"))]), 1: .95}); n2("ShaderNodeOutputMaterial", {0: e.outputs[0]}); n2("ShaderNodeOutputAOV", {"Value": .5}, aov_name="Metal")
    r = 9 * 2 / PX; h = 24 * 2 / PX; g = empty("g"); a = 2 * math.pi / 6; t = 60.0 * k / n
    # două piramide lipite: coaja și, în ea, un miez mic care se rotește invers
    for mat, q, w in ((m, 1.0, t), (n2.m, .52, -t * 2)):
        V = [(0, 0, 1)] + [(r * math.cos(a * i + a / 2), r * math.sin(a * i + a / 2), 0) for i in range(6)] + [(0, 0, -1)]
        o = add("c", V, [(0, 1 + i, 1 + (i + 1) % 6) for i in range(6)] + [(7, 1 + (i + 1) % 6, 1 + i) for i in range(6)], mat, None, smooth=False)
        o.matrix_world = Matrix.Rotation(math.radians(-90), 4, "X") @ Matrix.Rotation(math.radians(w), 4, "Z") @ Matrix.Diagonal((q * .8 if q < 1 else 1, q * .8 if q < 1 else 1, h * q, 1))


def cer_centura(out):
    """Cerul lumii 2: un văl de gheață turcoaz și violet, stele dese și praful unui inel îndepărtat."""
    from scipy.ndimage import gaussian_filter
    from zgomot import fbm, warp, step, grad, srgb8
    h, w = 640, 512; wx = fbm((h, w), (5, 4), 143, 4); d = warp(fbm((h, w), (5, 4), 141, 6, .55), wx * 110, wx * 70); e = warp(fbm((h, w), (5, 4), 157, 6, .55, True), wx * 90, -wx * 60); dens, rid = step(-.2, .5, d), step(.42, .95, e)
    col = grad(dens, [(0, "#010208"), (.4, "#03101c"), (.72, "#0c3550"), (1, "#2a8a9c")]) * (.35 + 1.2 * rid[..., None]) + grad(step(.05, .6, warp(fbm((h, w), (5, 4), 188, 5), -wx * 80, wx * 80)), [(0, "#000000"), (1, "#2c1a6a")]) * (.35 + .8 * rid[..., None])
    r = np.random.default_rng(23); st = np.zeros((h, w, 3), np.float32)
    for n, s, p in ((760, .46, .22), (130, .62, .6), (14, .95, 2.4)):
        l = np.zeros((h, w, 3), np.float32); y, x = r.integers(0, h, n), r.integers(0, w, n); t = r.random(n); l[y, x] = np.stack([.55 + .45 * t, .85 + .1 * t, 1.1 - .2 * t], -1) * (r.random(n)[:, None] ** 2 * .8 + .2); st += np.stack([gaussian_filter(l[..., k], s, mode="wrap") for k in range(3)], -1) * p * (2 * np.pi * s * s)
    Image.fromarray(srgb8(col * .85 + st * (1 - .6 * dens[..., None]), 5)).save(f"{out}/centura_cer.png")


def randeaza(out, nume, ss, mostre):
    kit.SS = ss; s = reset(); s.cycles.samples = mostre; s.render.use_persistent_data = False; globals()[nume]()
    w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; b = w.node_tree.nodes["Background"]; b.inputs[0].default_value = (.10, .15, .30, 1); b.inputs[1].default_value = .45
    for d, e, c, a in SORI.get(nume) or (((-2.6, 2.2, 3.0), 4.6, (1, .98, .95), .04), ((3.0, -1.2, 1.4), 1.3, (.45, .5, 1.0), .3), ((-1.0, -3.0, .8), .7, (.2, .9, .9), .3)):
        l = bpy.data.lights.new("s", "SUN"); l.energy = e; l.color = c; l.angle = a; o = bpy.data.objects.new("s", l); bpy.context.collection.objects.link(o); o.rotation_euler = Vector(d).to_track_quat("Z", "Y").to_euler()
    camera(W * PX, H * PX, (W / 2, H / 2)); q = shot(); a = np.clip(q["a"], 0, 1); k = np.maximum(a, 1e-4)[..., None]
    col = np.dstack([srgb(tone(q["rgb"] / k)), a]); n = q["n"] / k; n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-4); m = np.clip(q["m"] / k[..., 0], 0, 1)
    # culoarea se scrie nepremultiplicată; sub alfa zero rămâne negru, ca marginea să nu prindă halou
    Image.fromarray((np.clip(col, 0, 1) * 255 + .5).astype(np.uint8), "RGBA").save(f"{out}/{nume}.png"); h = np.dstack([n[..., 0] * .5 + .5, n[..., 1] * .5 + .5, m]); h[a < .004] = (.5, .5, 0); Image.fromarray((np.clip(h, 0, 1) * 255 + .5).astype(np.uint8)).save(f"{out}/{nume}_n.png")


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    if sys.argv[2] == "cristal":   # cadrele cristalului, pentru pagina comună
        for k in range(12): reset(); studio(1.25); cristal(k); camera(44, 104); c, m = bake(shot()); m[..., 2] = np.where(c[..., 3] > 2, np.minimum(m[..., 2], 118), 0); np.savez_compressed(f"{sys.argv[1]}/cristal.{k}.npz", c=c, m=m)
        sys.exit()
    randeaza(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 2, int(sys.argv[4]) if len(sys.argv) > 4 else 24); globals()["cer_" + sys.argv[2]](sys.argv[1])
