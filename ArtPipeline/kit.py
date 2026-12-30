"""Unelte comune pentru modelarea din cod: materiale, forme netede, cameră și export cu hărți de lumină.
Convenție: nava privește spre +Y, sus este +Z, camera stă deasupra. 1 unitate = PX pixeli de ecran."""
import math, os, sys, tempfile
import bpy
import addon_utils, bmesh, numpy as np
from mathutils import Euler, Matrix, Vector

PX = 32.0
SS = 4           # randare la de 4 ori mărimea finală
addon_utils.enable("cycles")


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    s.cycles.samples = 28
    s.cycles.use_denoising = True
    s.cycles.max_bounces = 6
    s.cycles.sample_clamp_indirect = 4
    s.render.film_transparent = True
    s.view_settings.view_transform = "Standard"
    s.render.image_settings.media_type = "MULTI_LAYER_IMAGE"
    s.render.image_settings.file_format = "OPEN_EXR_MULTILAYER"
    s.render.image_settings.color_depth = "16"
    s.render.threads_mode = "FIXED"
    s.render.threads = int(os.environ.get("FIRE", "4"))
    v = bpy.context.view_layer
    v.use_pass_normal = v.use_pass_emit = True
    a = v.aovs.add(); a.name = "Metal"; a.type = "VALUE"
    return s


# ---------- materiale ----------
def lin(h):
    """Culoare sRGB „#rrggbb” în valori liniare."""
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c) + (1,)


class N:
    """Scriere scurtă pentru noduri de material."""
    def __init__(s, name):
        s.m = bpy.data.materials.new(name); s.m.use_nodes = True; s.t = s.m.node_tree; s.t.nodes.clear()
    def __call__(s, kind, _in=None, **kw):
        n = s.t.nodes.new(kind)
        for k, v in kw.items(): setattr(n, k, v)
        for k, v in (_in or {}).items():
            sock = n.inputs[k]
            if isinstance(v, bpy.types.NodeSocket): s.t.links.new(v, sock)
            else: sock.default_value = v
        return n
    def math(s, op, a, b=0.0, c=None, clamp=False):
        i = {0: a, 1: b}
        if c is not None: i[2] = c
        return s("ShaderNodeMath", i, operation=op, use_clamp=clamp).outputs[0]
    def mix(s, f, a, b):
        n = s.t.nodes.new("ShaderNodeMix"); n.data_type = "RGBA"
        for k, v in ((0, f), (6, a), (7, b)):
            if isinstance(v, bpy.types.NodeSocket): s.t.links.new(v, n.inputs[k])
            else: n.inputs[k].default_value = v
        return n.outputs[2]
    def ramp(s, x, stops):
        n = s("ShaderNodeValToRGB", {0: x}); e = n.color_ramp.elements
        while len(e) < len(stops): e.new(0.5)
        for q, (p, c) in zip(e, stops): q.position = p; q.color = c if isinstance(c, tuple) else (c, c, c, 1)
        return n.outputs[0]


def hull(name, color, metal=0.55, rough=0.32, panel=0.42, accent=None, accent_mask=None, wear=0.55, line=0.5, seed=0.0):
    """Metal vopsit: panouri cu rosturi fine, variație între plăci, muchii lustruite și murdărie în îmbinări."""
    n = N(name)
    o = n("ShaderNodeTexCoord").outputs["Object"]
    sep = n("ShaderNodeSeparateXYZ", {0: o})
    x, y, z = sep.outputs
    ax = n.math("ABSOLUTE", x)
    sym = n("ShaderNodeCombineXYZ", {0: n.math("ADD", ax, seed), 1: y, 2: z}).outputs[0]
    # rosturi: două rețele de „cărămizi”, una mare și una mică
    def grid(scale, w, h, m, off):
        v = n("ShaderNodeCombineXYZ", {0: y, 1: n.math("ADD", ax, off), 2: 0.0}).outputs[0]
        b = n("ShaderNodeTexBrick", {"Vector": v, "Scale": scale, "Mortar Size": m, "Mortar Smooth": 0.4, "Brick Width": w, "Row Height": h, "Color1": (0.25, 0.25, 0.25, 1), "Color2": (1, 1, 1, 1), "Mortar": (0.6, 0.6, 0.6, 1)})
        return b.outputs["Fac"], b.outputs["Color"]
    big, tone = grid(1.0, panel * 1.7, panel, 0.013, 0.11 + seed)
    small, tone2 = grid(1.0, panel * 0.62, panel * 0.5, 0.006, 0.04 + seed)
    lines = n.math("MAXIMUM", big, n.math("MULTIPLY", small, 0.55), clamp=True)
    base = lin(color) if isinstance(color, str) else color
    c = n.mix(n.math("MULTIPLY", tone, 0.20), base, tuple(v * 0.62 for v in base[:3]) + (1,))
    c = n.mix(n.math("MULTIPLY", tone2, 0.10), c, tuple(min(1, v * 1.25) for v in base[:3]) + (1,))
    if accent and accent_mask:
        c = n.mix(accent_mask(n, ax, y, z), c, lin(accent))
    noise = n("ShaderNodeTexNoise", {"Vector": sym, "Scale": 9.0, "Detail": 4.0}).outputs[0]
    geo = n("ShaderNodeNewGeometry").outputs["Pointiness"]
    edge = n.ramp(geo, [(0.515, 0.0), (0.56, 1.0)])
    edge = n.math("MULTIPLY", edge, n.math("MULTIPLY", wear, n.ramp(noise, [(0.40, 0.2), (0.6, 1.0)])))
    cav = n.ramp(geo, [(0.42, 1.0), (0.49, 0.0)])
    c = n.mix(edge, c, (0.78, 0.82, 0.88, 1))
    c = n.mix(n.math("MULTIPLY", cav, 0.6), c, (0.01, 0.012, 0.018, 1))
    c = n.mix(n.math("MULTIPLY", lines, line), c, (0.006, 0.008, 0.014, 1))
    jar = None
    if os.environ.get("RANITA"):
        # panouri crăpate: fisuri subțiri în câteva zone, funingine în jur și jar în adâncime
        zona = n.ramp(n("ShaderNodeTexNoise", {"Vector": o, "Scale": 1.7, "Detail": 1.0, "W": 3.1}, noise_dimensions="4D").outputs[0], [(0.50, 0.0), (0.60, 1.0)])
        stramb = n("ShaderNodeVectorMath", {0: o, 1: n("ShaderNodeVectorMath", {0: n("ShaderNodeTexNoise", {"Vector": o, "Scale": 6.0}).outputs[1], "Scale": 0.16}, operation="SCALE").outputs[0]}, operation="ADD").outputs[0]
        v = n("ShaderNodeTexVoronoi", {"Vector": stramb, "Scale": 2.3}, feature="DISTANCE_TO_EDGE").outputs[0]
        fis = n.math("MULTIPLY", n.ramp(v, [(0.045, 1.0), (0.075, 0.0)]), zona); fun = n.math("MULTIPLY", n.ramp(v, [(0.0, 0.85), (0.22, 0.12)]), zona)
        c = n.mix(fun, c, (0.012, 0.011, 0.012, 1)); c = n.mix(fis, c, (0.0, 0.0, 0.0, 1)); jar = n.math("MULTIPLY", n.ramp(v, [(0.004, 1.0), (0.024, 0.0)]), n.math("MULTIPLY", zona, 1.1))
    r = n.math("ADD", rough, n.math("MULTIPLY", n.math("SUBTRACT", noise, 0.5), 0.25), clamp=True)
    r = n.math("ADD", r, n.math("MULTIPLY", lines, 0.3), clamp=True)
    mt = n.math("MAXIMUM", metal, edge)
    bump = n("ShaderNodeBump", {"Height": n.math("SUBTRACT", 1.0, lines), "Strength": 0.55, "Distance": 0.03}).outputs[0]
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": c, "Metallic": mt, "Roughness": r, "Normal": bump, "Coat Weight": 0.35, "Coat Roughness": 0.12, **({"Emission Color": (1.0, 0.20, 0.03, 1), "Emission Strength": jar} if jar else {})})
    n("ShaderNodeOutputMaterial", {0: p.outputs[0]})
    gloss = n.math("MULTIPLY", n.math("SUBTRACT", 1.0, r), n.math("ADD", 0.35, n.math("MULTIPLY", mt, 0.65)))
    n("ShaderNodeOutputAOV", {"Value": gloss}, aov_name="Metal")
    return n.m


def plain(name, color, metal=0.0, rough=0.4, coat=0.0):
    n = N(name)
    p = n("ShaderNodeBsdfPrincipled", {"Base Color": lin(color), "Metallic": metal, "Roughness": rough, "Coat Weight": coat, "Coat Roughness": 0.05})
    n("ShaderNodeOutputMaterial", {0: p.outputs[0]})
    n("ShaderNodeOutputAOV", {"Value": (1 - rough) * (0.35 + 0.65 * max(metal, coat))}, aov_name="Metal")
    return n.m


def glow(name, color, power=6.0):
    n = N(name); e = n("ShaderNodeEmission", {0: lin(color), 1: power}); n("ShaderNodeOutputMaterial", {0: e.outputs[0]}); return n.m


# ---------- forme ----------
def add(name, verts, faces, mat, parent=None, smooth=True, sub=0, bevel=0.0):
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(v) for v in verts], [], faces); m.validate(); m.update()
    bm = bmesh.new(); bm.from_mesh(m); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(m); bm.free()
    o = bpy.data.objects.new(name, m); bpy.context.collection.objects.link(o); o.data.materials.append(mat)
    if parent: o.parent = parent
    if bevel:
        b = o.modifiers.new("b", "BEVEL"); b.width = bevel; b.segments = 3; b.limit_method = "ANGLE"; b.angle_limit = math.radians(28); b.harden_normals = False
    if sub:
        s = o.modifiers.new("s", "SUBSURF"); s.levels = s.render_levels = sub
    if smooth:
        for p in m.polygons: p.use_smooth = True
    return o


def curve(points, n):
    """Interpolare Catmull-Rom monotonă în parametru: puncte (t, valori...)."""
    P = np.array(points, float); t = np.linspace(P[0, 0], P[-1, 0], n); out = np.zeros((n, P.shape[1])); out[:, 0] = t
    for k in range(1, P.shape[1]):
        y = P[:, k]; x = P[:, 0]; d = np.diff(y) / np.diff(x); m = np.zeros(len(x)); m[0], m[-1] = d[0], d[-1]
        for i in range(1, len(x) - 1): m[i] = 0 if d[i - 1] * d[i] <= 0 else 2 * d[i - 1] * d[i] / (d[i - 1] + d[i])
        j = np.clip(np.searchsorted(x, t, "right") - 1, 0, len(x) - 2); h = x[j + 1] - x[j]; u = (t - x[j]) / h
        out[:, k] = (2 * u**3 - 3 * u**2 + 1) * y[j] + (u**3 - 2 * u**2 + u) * h * m[j] + (-2 * u**3 + 3 * u**2) * y[j + 1] + (u**3 - u**2) * h * m[j + 1]
    return out


def body(name, prof, mat, parent=None, n=40, m=40, e=2.4, sub=1, flat=0.62):
    """Corp tras de-a lungul lui Y. prof: (y, jumătate de lățime, înălțime sus, z centru). `flat` turtește burta."""
    V, F = [], []
    for y, w, h, z in curve(prof, n):
        for k in range(m):
            a = 2 * math.pi * k / m; c, s = math.cos(a), math.sin(a)
            V.append((w * math.copysign(abs(c) ** (2 / e), c), y, z + (h if s > 0 else h * flat) * math.copysign(abs(s) ** (2 / e), s)))
    for i in range(n - 1):
        for k in range(m): a, b = i * m + k, i * m + (k + 1) % m; F.append((a, b, b + m, a + m))
    F.append(tuple(range(m))[::-1]); F.append(tuple(range((n - 1) * m, n * m)))
    return add(name, V, F, mat, parent, sub=sub)


def wing(name, prof, mat, parent=None, n=22, m=26, side=1, sub=1, sharp=0.55):
    """Aripă pe X. prof: (x, bord de atac y, bord de fugă y, grosime, z)."""
    V, F = [], []
    for x, le, te, th, z in curve(prof, n):
        for k in range(m):
            a = 2 * math.pi * k / m; u = 0.5 + 0.5 * math.cos(a)        # 1 = bordul de atac
            t = th * abs(math.sin(a)) ** 0.8 * (0.35 + 0.65 * u ** sharp)
            V.append((side * x, te + (le - te) * u, z + (t if math.sin(a) > 0 else -t * 0.5)))
    for i in range(n - 1):
        for k in range(m): a, b = i * m + k, i * m + (k + 1) % m; F.append((a, b, b + m, a + m))
    F.append(tuple(range(m))); F.append(tuple(range((n - 1) * m, n * m)))
    return add(name, V, F, mat, parent, sub=sub)


def plate(name, pts, z0, z1, mat, parent=None, bevel=0.02, top=None):
    """Placă decupată după conturul `pts` (x, y), cu muchii teșite. `top` micșorează fața de sus."""
    n = len(pts); cx = sum(p[0] for p in pts) / n; cy = sum(p[1] for p in pts) / n; k = top or 1
    V = [(x, y, z0) for x, y in pts] + [(cx + (x - cx) * k, cy + (y - cy) * k, z1) for x, y in pts]
    F = [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
    return add(name, V, F, mat, parent, smooth=True, bevel=bevel)


def tube(name, prof, mat, parent=None, at=(0, 0, 0), axis="Y", m=36, cap=True):
    """Corp de rotație: prof (poziție pe axă, rază). Se poate întoarce înăuntru, pentru duze."""
    V, F = [], []; n = len(prof)
    for d, r in prof:
        for k in range(m):
            a = 2 * math.pi * k / m; c, s = r * math.cos(a), r * math.sin(a)
            p = {"Y": (c, d, s), "Z": (c, s, d), "X": (d, c, s)}[axis]; V.append(tuple(p[i] + at[i] for i in range(3)))
    for i in range(n - 1):
        for k in range(m): a, b = i * m + k, i * m + (k + 1) % m; F.append((a, b, b + m, a + m))
    if cap: F.append(tuple(range(m))); F.append(tuple(range((n - 1) * m, n * m)))
    return add(name, V, F, mat, parent, bevel=0.012)


def ball(name, r, at, mat, parent=None, scale=(1, 1, 1), seg=40):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=seg // 2, radius=r); m = bpy.data.meshes.new(name); bm.to_mesh(m); bm.free()
    o = bpy.data.objects.new(name, m); bpy.context.collection.objects.link(o); o.data.materials.append(mat); o.location = at; o.scale = scale
    if parent: o.parent = parent
    for p in m.polygons: p.use_smooth = True
    return o


def empty(name, parent=None, at=(0, 0, 0)):
    o = bpy.data.objects.new(name, None); bpy.context.collection.objects.link(o); o.location = at
    if parent: o.parent = parent
    return o


# ---------- lumină, cameră, export ----------
def area(at, size, power, color, look=(0, 0, 0)):
    l = bpy.data.lights.new("a", "AREA"); l.shape = "RECTANGLE"; l.size, l.size_y = size; l.energy = power; l.color = color
    o = bpy.data.objects.new("a", l); bpy.context.collection.objects.link(o); o.location = at
    o.rotation_euler = (Vector(look) - Vector(at)).to_track_quat("-Z", "Y").to_euler(); return o


def studio(power=1.0):
    """Lumină de studio neutră. Culoarea lumii și reflexiile vii se adaugă în joc, din shader."""
    w = bpy.data.worlds.new("w"); bpy.context.scene.world = w; w.use_nodes = True
    b = w.node_tree.nodes["Background"]; b.inputs[0].default_value = (0.20, 0.26, 0.36, 1); b.inputs[1].default_value = 0.55 * power
    area((-3.4, 3.2, 5.2), (1.6, 4.2), 330 * power, (1.0, 0.985, 0.95))
    area((4.6, 1.0, 3.4), (0.7, 5.0), 95 * power, (0.62, 0.78, 1.0))
    area((0.4, -5.0, 3.0), (5.0, 0.6), 80 * power, (0.75, 0.85, 1.0))
    s = bpy.data.lights.new("s", "SUN"); s.energy = 1.5 * power; s.angle = 0.12; o = bpy.data.objects.new("s", s); bpy.context.collection.objects.link(o)
    o.rotation_euler = (Vector((0, 0, 0)) - Vector((-2.2, 3.0, 4.0))).to_track_quat("-Z", "Y").to_euler()


def camera(w, h, look=(0, 0)):
    """Cameră ortografică deasupra; w, h în pixeli finali."""
    s = bpy.context.scene; c = bpy.data.objects.get("cam")
    if not c: c = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); bpy.context.collection.objects.link(c); s.camera = c
    c.data.type = "ORTHO"; c.data.ortho_scale = max(w, h) / PX; c.location = (look[0], look[1], 20); c.rotation_euler = (0, 0, 0)
    s.render.resolution_x, s.render.resolution_y = int(w * SS), int(h * SS); s.render.resolution_percentage = 100


def shot():
    """Randează și întoarce tablouri la mărimea finală: culoare liniară premultiplicată, alfa, normale, metal, emisie."""
    import OpenEXR
    f = tempfile.mktemp(suffix=".exr"); bpy.context.scene.render.filepath = f; bpy.ops.render.render(write_still=True)
    g = {}
    for part in OpenEXR.File(f, separate_channels=True).parts:
        for k, v in part.channels.items():
            q = k.split("."); g.setdefault(q[-2] if len(q) > 1 else part.name(), {})[q[-1]] = np.asarray(v.pixels, np.float32)
    os.remove(f)
    def pick(n):
        r = [v for k, v in g.items() if k.lower().replace(" ", "").endswith(n.lower())]
        if not r: raise KeyError(f"{n}: {sorted(g)}")
        return r[0]
    def down(a): h, w = a.shape; return a.reshape(h // SS, SS, w // SS, SS).mean((1, 3))
    C = pick("Combined"); A = C["A"]
    nm = pick("Normal"); em = pick("Emission") if any(k.lower() == "emission" for k in g) else pick("Emit"); mt = pick("Metal"); mv = next(iter(mt.values()))
    out = {"rgb": np.stack([down(C[k]) for k in "RGB"], -1), "a": down(A), "n": np.stack([down(nm[k]) for k in "XYZ"], -1), "m": down(mv), "e": np.stack([down(em[k]) for k in "RGB"], -1)}
    return out


def srgb(x):
    x = np.clip(x, 0, 1); return np.where(x <= 0.0031308, x * 12.92, 1.055 * np.power(x, 1 / 2.4) - 0.055)


def tone(x):
    """Curbă blândă: lumina puternică se apropie de alb fără să ardă."""
    return np.where(x < 0.6, x, 0.6 + 0.4 * (1 - np.exp(-(x - 0.6) / 0.4)))


def bake(s):
    """Culoare RGBA (nepremultiplicată) și hartă RGB: normala x, normala y, apoi metal (0–0,49) sau emisie (0,51–1)."""
    a = np.clip(s["a"], 0, 1); q = np.maximum(a, 1e-4)[..., None]
    rgb = srgb(tone(s["rgb"] / q)); col = np.dstack([rgb, a])
    n = s["n"] / q; l = np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-4); n = n / l
    e = np.clip(s["e"].max(-1) / q[..., 0] / 3.0, 0, 1); m = np.clip(s["m"] / q[..., 0], 0, 1)
    b = np.where(e > 0.08, 0.51 + 0.49 * e, 0.49 * m)
    mp = np.dstack([n[..., 0] * 0.5 + 0.5, n[..., 1] * 0.5 + 0.5, b]); mp[a < 0.004] = (0.5, 0.5, 0)
    return (np.clip(col, 0, 1) * 255 + 0.5).astype(np.uint8), (np.clip(mp, 0, 1) * 255 + 0.5).astype(np.uint8)
