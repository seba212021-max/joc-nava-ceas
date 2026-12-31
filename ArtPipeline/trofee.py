"""Trofeele Endless, modelate 3D și rotite din coroană, plus platoul Hangarului.
python3 trofee.py <iesire> <bronz|argint|aur|safir|rubin|smarald|ametist|obsidian|diamant|coroana|platou> [cadre]
Un trofeu este o pagină ca a unei nave: `corp_<viraj>_0`, cu 24 de poziții pe o rotire completă."""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

W, H, N = 176, 224, 24
SUS = 66.0   # cât este aplecat obiectul spre cameră: se văd și fața, și gura cupei
out, care = sys.argv[1:3]; sel = [int(q) for q in sys.argv[3].split()] if len(sys.argv) > 3 else None
os.makedirs(out, exist_ok=True); reset(); studio(.62); root = empty("root"); g = empty("g", root)
V = lambda prof, mat, at=(0, 0, 0), par=None, m=64: tube("t", prof, mat, par or g, at, axis="Z", m=m, cap=prof[0][1] < .03 or prof[-1][1] < .03)


def soclu(piatra, metal, raza=.92):
    V([(-2.30, .02), (-2.30, raza), (-2.22, raza + .03), (-2.02, raza + .03), (-1.96, raza * .94), (-1.92, raza * .80), (-1.70, raza * .74), (-1.64, raza * .70), (-1.64, .02)], piatra)
    V([(-2.03, raza + .05), (-1.99, raza + .055), (-1.95, raza * .97)], metal); V([(-1.66, raza * .72), (-1.62, raza * .73), (-1.58, raza * .62), (-1.58, .02)], metal)


def bronz():
    """Cupa grea, cu două flăcări drept toarte și un jar aprins înăuntru."""
    br = hull("bronz", "#b8713a", metal=.95, rough=.24, panel=.0, wear=.15, line=.0); inc = plain("inchis", "#5a3018", .9, .34); lu = glow("jar", "#ff8a2a", 5.5); p = plain("piatra", "#1b1d24", .1, .22, 1)
    soclu(p, br); V([(-1.60, .52), (-1.50, .40), (-1.30, .19), (-1.05, .15), (-.95, .25), (-.85, .25), (-.78, .15), (-.60, .20)], br)
    V([(-.62, .16), (-.50, .46), (-.20, .78), (.25, .95), (.80, 1.02), (1.10, 1.10), (1.16, 1.12), (1.18, 1.06), (1.10, .98), (.80, .92), (.3, .84)], br); V([(.18, .955), (.24, .99), (.36, 1.0), (.42, .985)], inc); V([(.84, .03), (.80, .88), (.70, .90)], lu)
    for q in (-1, 1):
        e = empty("h", g, (0, 0, 0)); e.rotation_euler = (math.radians(90), 0, 0 if q > 0 else math.pi)
        plate("flacara", [(.80, -.30), (1.12, -.36), (1.44, -.10), (1.52, .30), (1.40, .62), (1.62, 1.00), (1.66, 1.55), (1.40, 1.18), (1.20, .92), (1.16, .60), (1.26, .28), (1.18, .02), (1.0, -.08), (.84, -.10)], -.17, .17, br, e, bevel=.08, top=.80)
    for k in range(14):   # cărbunii; flacăra vie o adaugă jocul
        a = k * 2.4; r = .20 * math.sqrt(k); ball("jar", .15 + .05 * (k % 3), (r * math.cos(a), r * math.sin(a), .92), lu if k % 3 else inc, g, (1, 1, .75), 20)


def argint():
    """Un strop de mercur prins în inele care se rotesc unul în altul."""
    ar = hull("argint", "#f4f8ff", metal=.86, rough=.12, panel=.0, wear=.05, line=.0); inc = plain("inchis", "#8ea0bf", .8, .22); lu = glow("lumina", "#7fd8ff", 4.6); p = plain("piatra", "#10141f", .1, .2, 1)
    soclu(p, ar, .86); V([(-1.60, .46), (-1.48, .30), (-1.20, .13), (-.90, .10), (-.76, .20), (-.70, .30), (-.66, .12)], ar)
    # stropul: o formă lichidă, cu unde
    vs, fs = [], []; NU, NV = 72, 44
    for j in range(NV + 1):
        v = j / NV; th = math.pi * v; r = .80 * math.sin(th) ** (1.15 if v < .5 else .9); z = .30 - .86 * math.cos(th) if v > .5 else .30 - .82 * math.cos(th)
        if v > .5: z += .55 * (v - .5) ** 2 * 4 * .55
        for i in range(NU): a = 2 * math.pi * i / NU; k = 1 + .055 * math.sin(3 * a + 5 * v) * math.sin(th) + .035 * math.sin(2 * a - 9 * v) * math.sin(th); vs.append((r * k * math.cos(a), r * k * math.sin(a), z))
    for j in range(NV):
        for i in range(NU): a, b = j * NU + i, j * NU + (i + 1) % NU; fs.append((a, b, b + NU, a + NU))
    add("strop", vs, fs, ar, g, sub=1)
    for (rx, ry, R, w) in ((68, 14, 1.12, .085), (-58, 40, 1.34, .070)):
        e = empty("inel", g, (0, 0, .34)); e.rotation_euler = (math.radians(rx), math.radians(ry), 0); V([(-w, R - .035), (-w, R + .02), (-w * .5, R + .06), (w * .5, R + .06), (w, R + .02), (w, R - .035), (-w, R - .035)], inc if R > 1.2 else ar, par=e, m=96)
        for k in range(4): a = k * math.pi / 2 + .4; ball("nod", .085, ((R + .05) * math.cos(a), (R + .05) * math.sin(a), 0), lu, e)


def aur():
    """Coroana: raze înalte cu pietre, un miez de lumină care plutește deasupra."""
    au = hull("aur", "#f0b63c", metal=1.0, rough=.16, panel=.0, wear=.08, line=.0); inc = plain("inchis", "#8a5a14", .95, .3); lu = glow("miez", "#fff0b0", 5.0); al = glow("piatra", "#52c8ff", 3.0); p = plain("piatra0", "#171218", .1, .2, 1)
    soclu(p, au); V([(-1.60, .50), (-1.46, .34), (-1.20, .16), (-.98, .16), (-.90, .28), (-.80, .28), (-.72, .18), (-.52, .50), (-.44, .80)], au)
    V([(-.46, .74), (-.44, .86), (-.36, .92), (-.22, .92), (-.14, .87), (-.14, .78), (-.40, .72)], au); V([(-.34, .925), (-.29, .955), (-.24, .925)], inc)
    for k in range(8):
        a = k * math.pi / 4; e = empty("r", g, (0, 0, 0)); e.rotation_euler = (math.radians(90), 0, a); mare = k % 2 == 0; h = 1.42 if mare else .92
        plate("raza", [(-.36, -.20), (.36, -.20), (.34, .12), (.22, .50), (.03, h), (-.03, h), (-.22, .50), (-.34, .12)], -.98, -.80, au, e, bevel=.04, top=.82); ball("vf", .085 if mare else .065, (0, h + .03, -.885), au, e); ball("piatra", .12 if mare else .08, (0, .14, -.985), al, e, (1, 1.5, .6))
    ball("soare", .36, (0, 0, .62), lu, g); e = empty("orb", g, (0, 0, .62)); e.rotation_euler = (math.radians(24), math.radians(12), 0); V([(-.03, .52), (-.03, .59), (.03, .59), (.03, .52), (-.03, .52)], au, par=e, m=72)


# ---------- trofeele 4–10 ----------
def fatete(nume, vs, fs, mats, par=None, bevel=.0, seed=1):
    """Piatră tăiată: fețe plate, fiecare în altă nuanță, ca lumina să se spargă pe ele la rotire."""
    o = add(nume, vs, fs, mats[0], par or g, smooth=False, bevel=bevel); z = np.random.default_rng(seed)
    for m in mats[1:]: o.data.materials.append(m)
    for f in o.data.polygons: f.material_index = int(z.integers(len(mats)))
    return o


def cristal(r, jos, sus, mats, at, rot=(0, 0, 0), par=None, n=6, seed=1, umar=.78):
    """Cristal natural: prismă cu `n` fețe, ușor neregulată, cu vârful tras într-o parte."""
    z = np.random.default_rng(seed); R = [r * (1 + .16 * (z.random() - .5)) for _ in range(n)]; A = [2 * math.pi * k / n + .18 * (z.random() - .5) for k in range(n)]; inel = lambda k, h: [(R[i] * k * math.cos(A[i]), R[i] * k * math.sin(A[i]), h) for i in range(n)]
    vs = inel(.70, jos) + inel(1, jos + (sus - jos) * umar) + [(r * .22, r * .1, sus), (0, 0, jos - r * .3)]; fs = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [(n + i, n + (i + 1) % n, 2 * n) for i in range(n)] + [((i + 1) % n, i, 2 * n + 1) for i in range(n)]
    o = fatete("cristal", vs, fs, mats, par, seed=seed); o.location = at; o.rotation_euler = tuple(math.radians(v) for v in rot); return o


def inclinat(at, a, plec):
    """Rotirea (în grade) a unui obiect vertical care se apleacă cu `plec` spre unghiul `a` din jurul axei."""
    q = Vector((math.cos(a) * math.sin(math.radians(plec)), math.sin(a) * math.sin(math.radians(plec)), math.cos(math.radians(plec)))).to_track_quat("Z", "Y").to_euler(); return tuple(math.degrees(v) for v in q)


def safir():
    """O explozie prinsă în cristal: safirul mare țâșnește din gheare de argint, cu așchiile oprite în aer."""
    ar = hull("argint", "#dfe8f6", metal=.95, rough=.16, panel=.0, wear=.05, line=.0); p = plain("piatra", "#0c1430", .1, .16, 1); lu = glow("lumina", "#6fc8ff", 4.2); M = [plain(f"s{k}", c, .35, .05, 1) for k, c in enumerate(("#1648e0", "#2f7bff", "#0a2a98", "#8cc4ff"))] + [plain("s4", "#1c5cf0", .35, .05, 1)]; M[3] = glow("fata", "#3f9cff", .85)
    soclu(p, ar, .90); V([(-1.60, .52), (-1.46, .36), (-1.24, .22), (-1.04, .30), (-.92, .50), (-.86, .52), (-.84, .40), (-.94, .02)], ar); V([(-.90, .44), (-.885, .30), (-.89, .02)], lu)
    cristal(.50, -.95, 1.78, M, (0, 0, 0), (0, 0, 10), seed=3, umar=.66)
    for k in range(7): a = k * 2 * math.pi / 7 + .3; h = (1.16, .82, 1.0, .70, 1.10, .78, .92)[k]; cristal(.21 + .04 * (k % 2), 0, h * 1.22, M, (.20 * math.cos(a), .20 * math.sin(a), -.84), inclinat(0, a, 34 + 9 * (k % 3)), seed=10 + k, umar=.70)
    for k in range(6):   # ghearele
        e = empty("gh", g, (0, 0, 0)); e.rotation_euler = (math.radians(90), 0, k * math.pi / 3); plate("gheara", [(.36, -1.10), (.60, -1.00), (.76, -.72), (.70, -.40), (.62, -.52), (.62, -.72), (.50, -.88), (.34, -.96)], -.05, .05, ar, e, bevel=.03, top=.8)
    for k in range(9): a = k * 2.4; r = .92 + .12 * (k % 3); z = -.10 + 1.55 * ((k * 5) % 9) / 9; cristal(.075 + .025 * (k % 2), -.13, .17, M, (r * math.cos(a), r * math.sin(a), z), inclinat(0, a, 62), seed=40 + k, umar=.6)
    for k in range(8): a = k * 2.4 + 1; ball("praf", .026, (1.12 * math.cos(a), 1.12 * math.sin(a), -.3 + .22 * k), lu, g)


def rubin():
    """Rubinul strâns între două coase care se urmăresc."""
    ot = hull("otel", "#aab2c2", metal=.98, rough=.17, panel=.0, wear=.2, line=.0); au = hull("aur", "#e0a040", metal=1, rough=.2, panel=.0, wear=.08, line=.0); inc = plain("inchis", "#23161c", .7, .3); p = plain("piatra", "#200a10", .1, .16, 1); lu = glow("tais", "#ff5a66", 3.6); M = [plain(f"r{k}", c, .3, .05, 1) for k, c in enumerate(("#c00c28", "#e8203c", "#7c0418", "#ff4a5c"))]
    soclu(p, au); V([(-1.60, .50), (-1.44, .30), (-1.20, .14), (-1.0, .14), (-.92, .24), (-.84, .24), (-.76, .12), (-.62, .12)], au)
    # rubinul: tăietură ovală, cu două centuri
    n = 10; inel = lambda r, z, d=0: [(r * math.cos(2 * math.pi * (k + d) / n), r * math.sin(2 * math.pi * (k + d) / n), z) for k in range(n)]; vs = inel(.22, -.52) + inel(.50, -.10, .5) + inel(.58, .28) + inel(.46, .68, .5) + inel(.20, 1.0) + [(0, 0, -.68), (0, 0, 1.06)]; fs = []
    for j in range(4):
        for k in range(n):
            a, b, c, d = j * n + k, j * n + (k + 1) % n, (j + 1) * n + k, (j + 1) * n + (k + 1) % n; fs += [(a, b, c), (b, d, c)] if j % 2 == 0 else [(a, b, d), (a, d, c)]
    fs += [((k + 1) % n, k, 5 * n) for k in range(n)] + [(4 * n + k, 4 * n + (k + 1) % n, 5 * n + 1) for k in range(n)]; fatete("rubin", vs, fs, M, seed=5)
    for q in range(3):
        e = empty("coasa", g, (0, 0, .24)); e.rotation_euler = (math.radians(90), 0, 2 * math.pi / 3 * q + .25); arc = lambda R, w, a0, a1, cx=0, m=26: [((R + w(u)) * math.cos(math.radians(a0 + (a1 - a0) * u)) + cx, (R + w(u)) * math.sin(math.radians(a0 + (a1 - a0) * u))) for u in np.linspace(0, 1, m)]
        ext = arc(1.16, lambda u: .16 * u, -62, 106); inn = arc(1.04, lambda u: .24 * u ** 3 - .34 * math.sin(math.pi * u) ** 1.2, -62, 103)[::-1]; plate("lama", ext + inn, -.05, .05, ot, e, bevel=.035, top=.94); plate("tais", arc(1.175, lambda u: .16 * u, -56, 100) + arc(1.15, lambda u: .16 * u, -56, 100)[::-1], -.022, .022, lu, e, bevel=.004)
        plate("maner", [(.10, -1.00), (.30, -1.12), (.62, -1.10), (.70, -.86), (.52, -.80), (.40, -.92), (.16, -.86)], -.09, .09, au, e, bevel=.035); ball("nit", .07, (.55, -.96, -.10), lu, e)
    V([(-.60, .12), (-.56, .26), (-.50, .30), (-.40, .32), (-.40, .22)], au); V([(1.00, .20), (1.06, .22), (1.12, .12), (1.24, .05), (1.34, .012)], au)


def smarald():
    """Drona de companie, așezată pe un cuib de smaralde."""
    al = hull("alb", "#e9f3ee", metal=.35, rough=.2, panel=.5, wear=.1, line=.45); au = hull("aur", "#dcae52", metal=1, rough=.2, panel=.0, wear=.08, line=.0); inc = plain("inchis", "#0a1f1a", .5, .2, 1); p = plain("piatra", "#0a1c17", .1, .16, 1); lu = glow("ochi", "#7dffc4", 4.6); M = [plain(f"m{k}", c, .3, .05, 1) for k, c in enumerate(("#0c9a5c", "#16c878", "#066238", "#42e89c"))]
    soclu(p, au); V([(-1.60, .52), (-1.46, .36), (-1.26, .24), (-1.10, .34), (-1.00, .58), (-.94, .60), (-.92, .50), (-.98, .02)], au)
    for k in range(9): a = k * 2 * math.pi / 9; cristal(.20, 0, .74 + .20 * (k % 3), M, (.24 * math.cos(a), .24 * math.sin(a), -1.0), inclinat(0, a, 44 + 6 * (k % 2)), seed=k + 2, umar=.74)
    cristal(.36, -1.0, -.18, M, (0, 0, 0), seed=31, umar=.6)
    # drona: corp rotund, un ochi mare, două aripioare și antene curioase
    d = empty("dr", g, (0, 0, .52)); d.rotation_euler = (0, math.radians(-7), 0); ball("cap", .60, (0, 0, 0), al, d, (1, .92, .92), 56)
    tube("rama", [(-.10, .33), (-.02, .40), (.06, .40), (.10, .33)], au, d, (0, -.50, .04), axis="Y", m=48); ball("orbita", .36, (0, -.40, .04), inc, d, (1, .62, 1), 40); ball("iris", .20, (0, -.545, .05), lu, d, (1, .5, 1), 30); ball("pupila", .085, (0, -.63, .05), inc, d, (1, .5, 1), 20); ball("sclip", .05, (.10, -.64, .15), lu, d, (1, .5, 1), 14)
    tube("br", [(-.52, .10), (-.50, .30), (-.40, .47), (-.34, .49), (-.32, .47)], au, d, (0, 0, -.06), axis="Z", m=48)
    for q in (-1, 1):
        ball("umar", .15, (q * .58, .02, .02), au, d); a = empty("ar", d, (q * .62, .02, .02)); a.rotation_euler = (math.radians(90), 0, 0); plate("aripa", [(q * x, y) for x, y in ((.02, -.10), (.34, -.02), (.62, .26), (.70, .62), (.46, .46), (.22, .34), (.02, .14))], -.05, .05, al, a, bevel=.03, top=.8); plate("lin", [(q * x, y) for x, y in ((.12, .04), (.36, .10), (.56, .36), (.52, .38), (.32, .20), (.10, .12))], .045, .065, lu, a, bevel=.004); plate("lin2", [(q * x, y) for x, y in ((.12, .04), (.36, .10), (.56, .36), (.52, .38), (.32, .20), (.10, .12))], -.065, -.045, lu, a, bevel=.004)
        for k in range(8): u = k / 7; ball("ant", .030 * (1 - .4 * u), (q * (.20 + .20 * u * u), .02, .52 + .40 * u), inc, d)
        ball("bec", .068, (q * .41, .02, .95), lu, d)
    tube("jet", [(.0, .16), (.10, .20), (.20, .15), (.20, .10), (.12, .02)], inc, d, (0, .50, -.02), axis="Y", m=30); ball("jar", .11, (0, .64, -.02), lu, d, (1, .5, 1), 18)


def ametist():
    """O geodă în inel: afară piatră aspră, înăuntru dinți de ametist în jurul unei lumini care plutește."""
    ro = hull("roca", "#3a3444", metal=.10, rough=.72, panel=.0, wear=.35, line=.0); ar = hull("argint", "#c9c4de", metal=.95, rough=.18, panel=.0, wear=.05, line=.0); p = plain("piatra", "#160f24", .1, .16, 1); lu = glow("miez", "#c890ff", 3.2); M = [plain(f"a{k}", c, .3, .05, 1) for k, c in enumerate(("#7a34d8", "#9c5cf4", "#4a1696", "#c08cff"))]
    soclu(p, ar); V([(-1.60, .50), (-1.44, .32), (-1.22, .18), (-1.06, .24), (-.96, .40), (-.88, .42), (-.86, .30)], ar)
    e = empty("in", g, (0, 0, .36)); e.rotation_euler = (math.radians(90), 0, 0); z = np.random.default_rng(8); vs, fs = [], []; NU, NV = 84, 26
    f1 = [(k, z.random() * 6.28, .05 / (1 + .25 * k)) for k in (3, 5, 8, 13, 19)]; f2 = [(k, l, z.random() * 6.28, .045 / (1 + .12 * k)) for k, l in ((4, 1), (7, 2), (11, 3), (17, 2), (23, 4), (31, 5))]
    for i in range(NU):
        a = 2 * math.pi * i / NU; R = 1.03 + sum(q * math.sin(k * a + f) for k, f, q in f1); gr = .30 + .05 * math.sin(2 * a + 1)
        for j in range(NV): b = 2 * math.pi * j / NV; w = gr * (1 + sum(q * math.sin(k * a + l * b + f) for k, l, f, q in f2) * 3.0) * (1 if math.cos(b) > -.2 else .8); vs.append(((R + w * math.cos(b)) * math.cos(a), (R + w * math.cos(b)) * math.sin(a), w * 1.10 * math.sin(b)))
    for i in range(NU):
        for j in range(NV): a, b = i * NV + j, ((i + 1) % NU) * NV + j; fs.append((a, b, ((i + 1) % NU) * NV + (j + 1) % NV, i * NV + (j + 1) % NV))
    add("roca", vs, fs, ro, e)
    k = 0
    for i in range(26):
        for q in (-1, 0, 1):
            k += 1; a = 2 * math.pi * (i + .33 * q) / 26; r = .84; L = (.34 + .22 * z.random()) * (1 if q == 0 else .80); u = Vector((-math.cos(a), -math.sin(a), q * .55 + .2 * (z.random() - .5))); o = cristal(.085 + .035 * z.random(), 0, L, M, (r * math.cos(a), r * math.sin(a), q * .15), par=e, seed=100 + k, umar=.66); o.rotation_euler = u.to_track_quat("Z", "Y").to_euler()
    ball("miez", .17, (0, 0, 0), lu, e, (1, 1, 1), 36)
    for q in (0, 1): i = empty("orb", e, (0, 0, 0)); i.rotation_euler = (math.radians(70), math.radians(50 - 100 * q), 0); V([(-.010, .27), (-.010, .295), (.010, .295), (.010, .27), (-.010, .27)], ar, par=i, m=60)
    for q in (-1, 1): h = empty("prindere", g, (0, 0, 0)); h.rotation_euler = (math.radians(90), 0, math.pi / 2 * (q - 1)); plate("br", [(.10, -1.0), (.42, -.98), (.80, -.74), (1.0, -.44), (.90, -.42), (.66, -.62), (.34, -.80), (.08, -.86)], -.12, .12, ar, h, bevel=.04, top=.85)


def obsidian():
    """Eclipsa: o sferă neagră cu cununa aprinsă, păzită de lame de sticlă vulcanică."""
    ob = plain("obsidian", "#0c0b14", .4, .07, 1); ob2 = plain("obsidian2", "#3a3650", .6, .14, 1); ob3 = plain("obsidian3", "#1c1a2a", .5, .10, 1); au = hull("aur", "#d9a03c", metal=1, rough=.18, panel=.0, wear=.08, line=.0); lu = glow("cununa", "#ffd38a", 5.2); jr = glow("jar", "#ff9a3c", 3.0); p = plain("piatra", "#0b0b10", .15, .14, 1); M = [ob, ob2, ob3]
    soclu(p, au); V([(-1.60, .50), (-1.44, .34), (-1.24, .22), (-1.08, .34), (-.98, .60), (-.90, .62), (-.88, .50), (-.94, .02)], au); V([(-.90, .52), (-.885, .34), (-.885, .02)], jr)
    for k in range(6):   # lame: țășnesc în afară și se întorc spre sferă
        e = empty("lama", g, (0, 0, 0)); e.rotation_euler = (math.radians(90), 0, k * math.pi / 3 + .2); mare = (1.30, .55)[k % 2]; f = lambda u: (.46 + .74 * math.sin(math.pi * min(1, u * .82)) * (1 - .12 * u), -.96 + (mare + .96) * u); w = lambda u: .19 * (1 - u) ** .8 * (.55 + 1.5 * u * (1 - u) + .45)
        U = np.linspace(0, 1, 9); vs = []; fs = []
        for u in U: x, y = f(u); vs += [(x - w(u) * .9, y, 0), (x, y - .02, w(u) * .55), (x + w(u) * 1.1, y, 0), (x, y - .02, -w(u) * .55)]
        for i in range(8):
            for j in range(4): a, b = i * 4 + j, i * 4 + (j + 1) % 4; fs.append((a, b, b + 4, a + 4))
        fs.append((0, 1, 2, 3)); fatete("ob", vs, fs, M, e, seed=k); T = [(f(u)[0] + w(u) * 1.1, f(u)[1]) for u in np.linspace(0, 1, 16)]; plate("tais", T + [(x - .035, y) for x, y in T[::-1]], -.018, .018, jr, e, bevel=.003)
    ball("luna", .56, (0, 0, .44), ob, g, (1, 1, 1), 64); s = empty("cor", g, (0, 0, .44)); s.rotation_euler = (math.radians(18), math.radians(-14), 0); V([(-.026, .57), (-.04, .63), (.0, .70), (.04, .63), (.026, .57), (-.026, .57)], lu, par=s, m=80)
    V([(-.90, .20), (-.60, .10), (-.30, .08), (-.12, .20), (-.02, .34), (-.02, .30)], au); s2 = empty("cor2", g, (0, 0, .44)); s2.rotation_euler = (math.radians(-28), math.radians(20), 0); V([(-.014, .80), (-.014, .84), (.014, .84), (.014, .80), (-.014, .80)], au, par=s2, m=80)
    for k in range(4): a = k * math.pi / 2; ball("nod", .055, (.82 * math.cos(a), .82 * math.sin(a), 0), lu, s2)


def diamant():
    """Diamantul, purtat de două valuri de auroră."""
    pl = hull("platina", "#eef4fa", metal=.95, rough=.12, panel=.0, wear=.04, line=.0); p = plain("piatra", "#0d1622", .1, .14, 1); M = [plain(f"d{k}", c, .30, .03, 1) for k, c in enumerate(("#dff4ff", "#9fd4f4", "#ffffff", "#6fa8d8", "#c8bff8", "#b4f4e0"))]; lu = glow("scantei", "#e8fbff", 4.0); AU = [glow(f"au{k}", c, 2.0) for k, c in enumerate(("#38ffa8", "#30e8d8", "#3aa8ff", "#7a6cff", "#c060ff"))]
    soclu(p, pl, .88); V([(-1.60, .48), (-1.46, .32), (-1.22, .16), (-1.0, .12), (-.86, .16), (-.78, .10)], pl)
    n = 12; inel = lambda r, z, d=0: [(r * math.cos(2 * math.pi * (k + d) / n), r * math.sin(2 * math.pi * (k + d) / n), z) for k in range(n)]
    vs = inel(.50, 1.24) + inel(.80, 1.06, .5) + inel(1.0, .74) + inel(1.0, .66) + inel(.56, .06, .5) + [(0, 0, -.62), (0, 0, 1.24)]; fs = []
    for j in (0, 1): 
        for k in range(n):
            a, b, c, d = j * n + k, j * n + (k + 1) % n, (j + 1) * n + k, (j + 1) * n + (k + 1) % n; fs += [(a, b, c), (b, d, c)] if j == 0 else [(a, b, d), (a, d, c)]
    for k in range(n): a, b = 2 * n + k, 2 * n + (k + 1) % n; fs.append((a, b, b + n, a + n)); c, d = 3 * n + k, 3 * n + (k + 1) % n; q = 4 * n + k; fs += [(c, d, q), (d, 4 * n + (k + 1) % n, q), (q, 4 * n + (k + 1) % n, 5 * n), (k, (k + 1) % n, 5 * n + 1)]
    fatete("diamant", vs, fs, M, seed=4)
    for q in (0, 1):   # panglica: urcă de la picior până la centură, se subțiază la capete
        N2 = 90; vs, fs = [], []
        for i in range(N2 + 1): u = i / N2; a = q * math.pi + 4.4 * u; r = .30 + .92 * math.sin(math.pi * min(1, u * .62)) ** .9; z = -.98 + 1.86 * u + .06 * math.sin(9 * u); w = .30 * math.sin(math.pi * u) ** .7 + .01; ex = .10 * math.sin(5 * u + q); vs += [(r * math.cos(a), r * math.sin(a), z - w * .5), ((r + ex * .5 + .03) * math.cos(a), (r + ex * .5 + .03) * math.sin(a), z), ((r + ex) * math.cos(a), (r + ex) * math.sin(a), z + w * .5)]
        for i in range(N2):
            for j in (0, 1): a = i * 3 + j; fs.append((a, a + 3, a + 4, a + 1))
        o = add("aurora", vs, fs, AU[0], g); m = o.modifiers.new("s", "SOLIDIFY"); m.thickness = .022
        for mt in AU[1:] + [pl]: o.data.materials.append(mt)
        for k, f in enumerate(o.data.polygons): i, j = divmod(k, 2); f.material_index = min(4, int(5 * i / N2)) if j == 1 else 5
    for k in range(4): e = empty("gh", g, (0, 0, 0)); e.rotation_euler = (math.radians(90), 0, k * math.pi / 2 + .4); plate("gheara", [(.08, -.84), (.20, -.72), (.42, -.42), (.38, -.36), (.18, -.56), (.06, -.68)], -.035, .035, pl, e, bevel=.02, top=.8)
    for k in range(6): a = k * 2.4; ball("sc", .032, (1.12 * math.cos(a), 1.12 * math.sin(a), 1.0 + .10 * (k % 3)), lu, g)


def coroana():
    """Coroana Infinită: nouă pietre, câte una din fiecare trofeu, și semnul infinitului plutind deasupra."""
    au = hull("aur", "#f2bc48", metal=1.0, rough=.14, panel=.0, wear=.08, line=.0); al = hull("alb", "#f6f1e6", metal=.5, rough=.14, panel=.0, wear=.05, line=.0); inc = plain("inchis", "#6e4610", .95, .28); p = plain("piatra", "#12101c", .1, .14, 1); lu = glow("inf", "#9fe8ff", 2.6); PI = [plain(f"p{k}", c, .3, .05, 1) for k, c in enumerate(("#c07038", "#dfe8f4", "#ffcf52", "#1f5cf0", "#e0203c", "#16c070", "#8c48ec", "#0a0a12", "#d8f4ff"))]
    soclu(p, au, .98); V([(-1.60, .60), (-1.46, .44), (-1.26, .26), (-1.10, .24), (-1.02, .34), (-.94, .34), (-.86, .28), (-.70, .60), (-.62, .92)], au)
    V([(-.64, .86), (-.62, .98), (-.54, 1.04), (-.24, 1.04), (-.16, .99), (-.16, .90), (-.58, .82)], au, m=96); V([(-.50, 1.045), (-.46, 1.06), (-.32, 1.06), (-.28, 1.045)], al, m=96)
    for k in range(9):
        a = 2 * math.pi * k / 9; e = empty("r", g, (0, 0, 0)); e.rotation_euler = (math.radians(90), 0, a + math.pi / 2); h = .74
        plate("raza", [(-.30, -.24), (.30, -.24), (.27, .06), (.15, .34), (.10, .46), (.02, h), (-.02, h), (-.10, .46), (-.15, .34), (-.27, .06)], .90, 1.04, au, e, bevel=.035, top=.80); plate("mij", [(-.13, -.02), (.13, -.02), (.07, .26), (0, .54), (-.07, .26)], 1.03, 1.075, al, e, bevel=.01, top=.8); ball("vf", .062, (0, h + .03, .97), au, e)
        n = 8; vs = [(.115 * math.cos(2 * math.pi * i / n), .15 * math.sin(2 * math.pi * i / n) - .39, 1.05) for i in range(n)] + [(.065 * math.cos(2 * math.pi * i / n), .085 * math.sin(2 * math.pi * i / n) - .39, 1.13) for i in range(n)]; fatete("piatra", vs, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [tuple(range(n, 2 * n))], [PI[k]], e)
        f = empty("mic", g, (0, 0, 0)); f.rotation_euler = (math.radians(90), 0, a + math.pi / 2 + math.pi / 9); plate("razam", [(-.13, -.18), (.13, -.18), (.03, .34), (-.03, .34)], .93, 1.02, au, f, bevel=.02, top=.82); ball("vfm", .045, (0, .36, .97), al, f)
    # infinitul: o panglică groasă care trece pe sub ea însăși
    ball("miez", .20, (0, 0, .12), glow("cald", "#ffcf6a", 3.0), g, (1, 1, .8), 30); V([(-.60, .30), (-.40, .22), (-.10, .14), (-.02, .20)], au); e = empty("inf", g, (0, 0, 1.42)); e.rotation_euler = (math.radians(90), 0, 0); vs, fs = [], []; NU, NV = 120, 14; P = lambda t: Vector((.80 * math.cos(t) / (1 + math.sin(t) ** 2), .86 * math.sin(t) * math.cos(t) / (1 + math.sin(t) ** 2), .13 * math.sin(t)))
    for i in range(NU):
        t = 2 * math.pi * i / NU; T = (P(t + .01) - P(t - .01)).normalized(); X = T.cross(Vector((0, 0, 1))).normalized(); Y = X.cross(T)
        for j in range(NV): b = 2 * math.pi * j / NV; q = P(t) + X * (.078 * math.cos(b)) + Y * (.095 * math.sin(b)); vs.append(tuple(q))
    for i in range(NU):
        for j in range(NV): a, b = i * NV + j, ((i + 1) % NU) * NV + j; fs.append((a, b, ((i + 1) % NU) * NV + (j + 1) % NV, i * NV + (j + 1) % NV))
    add("infinit", vs, fs, lu, e)


def platou():
    """Masa rotundă a Hangarului, văzută din același unghi; luminile de pe margine se aprind în joc."""
    c = hull("masa", "#4a5468", metal=.7, rough=.28, panel=.45, wear=.3, line=.7); inc = plain("inc", "#161b26", .5, .35); ot = plain("ot", "#a9b6cc", 1, .22)
    V([(-.55, 1.6), (-.50, 2.10), (-.18, 2.34), (-.10, 2.36), (-.02, 2.30), (0, 2.20), (0, 1.80)], c, m=96); V([(-.012, 1.82), (.012, 1.78), (.012, 1.60), (-.01, 1.56)], ot, m=96); V([(-.02, 1.58), (-.02, .02)], inc, m=96); V([(.01, 1.10), (.02, 1.06), (.01, 1.02)], ot, m=96); V([(.0, .42), (.03, .38), (.03, .02)], c)
    for k in range(12): a = k * math.pi / 6; e = empty("d", g, (0, 0, 0)); e.rotation_euler = (0, 0, a); plate("dinte", [(1.86, -.13), (2.16, -.15), (2.16, .15), (1.86, .13)], -.01, .035, inc, e, bevel=.015)


globals()[care]()
def randeaza(nume): c, m = bake(shot()); np.savez_compressed(f"{out}/{nume}.npz", c=c, m=m)
if care == "platou":
    camera(176, 96); root.rotation_euler = (-math.radians(62), 0, 0); bpy.context.view_layer.update(); randeaza("platou")
else:
    camera(W, H, (0, .06)); g.scale = (1.0,) * 3
    for k in range(N):
        if sel and k not in sel: continue
        root.rotation_euler = (-math.radians(SUS), 0, 0); g.rotation_euler = (0, 0, 2 * math.pi * k / N); bpy.context.view_layer.update(); randeaza(f"corp_{k}_0")
    z = [0.0, 0.0]; json.dump({f"{k},0": {"tun": [z, z], "motor": [], "varf": [], "bot": z, "miez": z} for k in range(N)}, open(f"{out}/ancore_0.json", "w"))
