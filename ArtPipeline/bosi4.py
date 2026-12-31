"""Boșii lumii 4, Nebuloasa Vie: carne care luminează, os și chitină. Roz și roșu, ca să se desprindă de decorul violet-turcoaz. Aceleași convenții ca în bosi.py.
bosi4.py <iesire> <familie> [cadre]"""
from bosi2 import *
from bosi3 import inel_la, nituri
from inamici import vie, os_, fuior
import random

PAL4 = {   # chitină, accent, umbră, lumini, plasmă; apoi carnea: adânc, mijloc, margine
    "clopot": ("#5a2c52", "#b01c4c", "#170f1a", "#ff3f86", "#ffb0cc", ["#2c0014", "#b80a40", "#ff4070", "#ffdcc8"], ("#3a0422", "#c8184e", "#ff8fb0")),
    "undita": ("#4a2430", "#a8182e", "#121017", "#ff3a5c", "#ffb8b0", ["#300008", "#c00a24", "#ff4a48", "#ffe2c0"], ("#26040e", "#8e1030", "#ff6a78")),
    "polip": ("#6c2c50", "#c43a6a", "#1a1016", "#ff4a90", "#ffc0d8", ["#30001a", "#c00c58", "#ff4a88", "#ffe0d8"], ("#4a0a30", "#e03a78", "#ffa8c4")),
    "molie": ("#c4704e", "#b0303c", "#1c1314", "#ff4460", "#ffc4b4", ["#300008", "#c0102c", "#ff5050", "#ffe4c4"], ("#5a0a1c", "#ee3c4c", "#ffb8a0")),
    "recif": ("#b03a54", "#c03a50", "#191014", "#ff4a78", "#ffc0c4", ["#300010", "#c00a3c", "#ff4a68", "#ffe4d0"], ("#420a20", "#cc2c58", "#ff9cac")),
    "calmar": ("#54202c", "#9a1430", "#140c10", "#ff345c", "#ffb0b4", ["#2c0008", "#b80828", "#ff3e50", "#ffdcc0"], ("#2e0412", "#a81238", "#ff7a90")),
    "inimi": ("#641e3c", "#b81440", "#160a10", "#ff2e6a", "#ffb0c4", ["#300010", "#c80838", "#ff3e64", "#ffdcd0"], ("#3c0216", "#c41444", "#ff86a0")),
    "nebuloasa": ("#6a2860", "#b0205c", "#180e1c", "#ff4090", "#ffc4dc", ["#2c0018", "#c00c50", "#ff4880", "#ffe4d8"], ("#36052a", "#b81c62", "#ff94bc")),
}
def pal(f):
    p = PAL4[f]; M = palet(*p[:6], foc=.78, trepte=(.20, .52, .80, 1.0), vine=1.7); M["vie"] = vie(*p[6], vine=.9, sc=1.25, tare=1.25); M["vie2"] = vie(p[6][0], p[6][0], p[6][1], vine=.6, sc=1.6, tare=1.0); M["vie3"] = vie(p[6][1], p[6][2], "#ffe4ea", vine=.2, sc=2.0, tare=.9); M["os"] = os_(); M["roz2"] = glow("br4", p[3], 1.9); M["roz"] = glow("br3", p[3], 1.35); return M
def bot(M, r, P, z0, z1, m="graf", t=.86): return plate("b", P, z0, z1, M[m], r, bevel=.045, top=t)
def bol(r, x, y, z, qx, qy, qz, m, seg=48): return ball("bol", 1.0, (x, y, z), m, r, (qx, qy, qz), seg)
def ochi(M, r, x, y, z, q, fanta=True, rot=0):
    """Ochi aprins, într-o orbită de chitină, cu pupilă în fantă."""
    inel_la(M, r, x, y, q * .98, q * 1.38, z - q * .3, z + q * .32, M["negru"], 30); ball("oc", q, (x, y, z), M["plasma"], r, (1, 1, .62), 30)
    if fanta: g = empty("g", r, (x, y, z + q * .52)); g.rotation_euler = (0, 0, R(rot)); ball("pu", q * .42, (0, 0, 0), M["negru"], g, (.36, 1.7, .5), 18)
def ventuze(M, r, P, n, q):
    """Un șir de ventuze aprinse pe un tentacul."""
    for k in range(n): u = k / n * (len(P) - 1.4) + .2; i = int(u); f = u - i; a, b = P[i], P[i + 1]; ball("v", q * (1 - .6 * k / n), (a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f + q * 1.5), M["roz2"], r, (1, 1, .6), 12)
def val(x, y, z, a, l, q, n=9, f0=0.0, w=5.5, up=0.0):
    """Punctele unui tentacul care pornește în direcția `a` și unduiește."""
    c, s = math.cos(R(a)), math.sin(R(a)); L = []
    for k in range(n): t = k / (n - 1); e = q * math.sin(t * w + f0) * t; L.append((x + c * l * t - s * e, y + s * l * t + c * e, z + up * t))
    return L
def clop(r, x, y, q, z, m, lob=12, taie=.60, lat=1.0, gros=.72, adanc=.05):
    """Clopotul unei meduze, cu vârful în jos (spre navă) și marginea festonată în sus."""
    V, F, k, H = [], [], 72, 14
    for j in range(H + 1):
        t = j / H; a = t * math.pi * taie
        for i in range(k): u = 2 * math.pi * i / k; w = 1 + adanc * math.cos(u * lob) * t; V.append((x + q * lat * math.sin(a) * w * math.cos(u), y - q * .92 * math.cos(a), z + q * gros * math.sin(a) * w * math.sin(u)))
    for j in range(H): F += [(j * k + i, j * k + (i + 1) % k, (j + 1) * k + (i + 1) % k, (j + 1) * k + i) for i in range(k)]
    return add("clop", V, F, m, r)


# ---------- Clopotul: o meduză uriașă cu inima la vedere ----------
def clopot(M, r, op):
    prindere(M, r, (.70, -.40), (.96, -.90))
    for k in range(9): s = (k - 4) / 4; fuior(val(s * .84, .40, -.20 + .05 * (k % 2), 90 - s * 26, 1.45 - .25 * abs(s), .16, f0=k * 1.7), .11 if k % 2 else .075, .018, M["vie" if k % 2 else "vie3"], r)
    clop(r, 0, .10, 1.16, -.06, M["vie"], 14, .60, 1.06, .30)
    for k in range(13): a = 2 * math.pi * (k + .5) / 13; ball("lob", .10, (1.17 * math.cos(a) * .99, .44 + .10 * abs(math.sin(a)), .30 * math.sin(a) + .02), M["roz"], r, (1, 1, .9), 14)
    # coastele de os se desfac ca niște degete peste inimă
    ball("inima", .42 + .06 * op, (0, -.12, .16), M["plasma"], r, (1, 1.05, .55)); inel_la(M, r, 0, -.12, .46, .60, .16, .32, M["negru"], 44)
    for k in range(8):
        g = rotit(r, 45 * k + 22.5, (0, -.12, 0)); d = .06 + .30 * op; plate("dg", [(d, -.03), (d + .30, -.12), (.72 + d * .3, -.10), (.80 + d * .3, 0), (.72 + d * .3, .10), (d + .30, .12), (d, .03)], .30, .44, M["os"], g, bevel=.03, top=.80)
    for s in (-1, 1): ochi(M, r, s * .84, .02, .22, .13); ochi(M, r, s * .66, .36, .22, .085, False); fuior([(s * .30, -.86, .06), (s * .60, -.80, .16), (s * .92, -.52, .18), (s * 1.10, -.14, .14), (s * 1.14, .24, .06)], .05, .035, M["os"], r)
def clopot_brat(M, r, s, x):
    fuior([(-s * .66, .20, -.08), (-s * .36, .26, -.02), (0, .20, .02)], .10, .13, M["vie2"], r)
    if x: ars(M, r, oglinda([(-.24, .36), (.16, .40), (.24, .10), (.04, .0), (-.22, .0)], s)); return
    for k, (a, l) in enumerate(((-118, .84), (-98, 1.02), (-78, 1.04), (-58, .84))): P = val((k - 1.5) * .13 * s, .10, .02 + .02 * k, a if s > 0 else 180 - a, l, .11, f0=k * 1.3); fuior(P, .10, .02, M["vie" if k % 2 else "vie3"], r); ventuze(M, r, P, 5, .034)
    clop(r, 0, .14, .38, .06, M["vie"], 9, .55, 1.1, .7); plate("sc", [(-.26, .30), (0, .50), (.26, .30), (.20, .04), (0, -.10), (-.20, .04)], .24, .38, M["os"], r, bevel=.04, top=.78); ball("o", .10, (0, .20, .36), M["roz2"], r, (1, 1, .6))
def coroana(M, r, x):
    if x: ars(M, r, [(-.30, .30), (.30, .32), (.22, .02), (.0, .12), (-.20, .0)]); return
    bol(r, 0, .06, .0, .36, .32, .24, M["vie"], 36); [plate("d", oglinda(P, s), .06, .22, M["os"], r, bevel=.03, top=.72) for s in (-1, 1) for P in ([(.04, .06), (.16, .10), (.15, -.30), (.05, -.62)], [(.20, .14), (.36, .20), (.42, -.20), (.28, -.46), (.28, -.14)])]; ball("o", .14, (0, .14, .22), M["plasma"], r, (1, 1, .55)); inel_la(M, r, 0, .14, .14, .21, .16, .27, M["negru"], 28)
def icra(M, r, x):
    ball("m", .27, (0, 0, .02), M["plasma"], r, (1, 1, .8)); ball("em", .11, (.05, -.04, .20), M["negru"], r, (1, 1.4, .6), 20)
    for k in range(5): g = rotit(r, 72 * k); plate("p", [(.22, -.13), (.42, -.20), (.60, 0), (.42, .20), (.22, .13)], -.10, .16, M["vie"], g, bevel=.05, top=.74); ball("l", .04, (.50, 0, .12), M["roz2"], g, seg=12)
def cirus(M, r, s, x):
    if x: ars(M, r, oglinda([(-.18, .30), (.14, .30), (.12, .04), (-.08, .06)], s)); return
    P = [(0, .34, .02), (s * .10, .12, .06), (s * .16, -.16, .06), (s * .02, -.44, .06), (-s * .12, -.62, .06), (-s * .02, -.80, .08), (s * .12, -.70, .08)]; fuior(P, .13, .03, M["vie"], r); ventuze(M, r, P, 6, .04); bol(r, 0, .32, .04, .20, .18, .18, M["graf"], 28); ball("o", .08, (0, .32, .20), M["roz2"], r, (1, 1, .6))


# ---------- Undița: pește de adânc cu gură uriașă ----------
def undita(M, r, op):
    prindere(M, r, (.74, -.30), (1.02, -.72))
    for k in range(7): s = (k - 3) / 3; plate("sp", [(s * .72 - .08, .78 - .16 * abs(s)), (s * .72 + .08, .78 - .16 * abs(s)), (s * 1.02, 1.50 - .34 * abs(s))], -.12, .08, M["os"] if k % 2 else M["vie2"], r, bevel=.02, top=.7)
    plate("mb", [(-1.00, .66), (-.70, 1.22), (-.36, 1.02), (0, 1.36), (.36, 1.02), (.70, 1.22), (1.00, .66), (0, .30)], -.10, .0, M["vie"], r, bevel=.02, top=.96)
    bol(r, 0, .20, -.02, 1.12, .86, .40, M["vie2"]); ball("gat", .84, (0, -.34, .02), M["plasma"], r, (1, .62 + .12 * op, .34))
    # falca de sus și cea de jos se depărtează
    d = .16 * op; plate("fs", [(-1.16, .16), (-.86, .62), (-.30, .84), (.30, .84), (.86, .62), (1.16, .16), (.98, -.18 + d * .4), (.52, -.02 + d * .5), (0, .06 + d * .5), (-.52, -.02 + d * .5), (-.98, -.18 + d * .4)], .12, .42, M["graf"], r, bevel=.08, top=.86)
    plate("fj", [(-1.10, -.12 - d * .3), (-.80, -.40 - d), (-.30, -.62 - d), (.30, -.62 - d), (.80, -.40 - d), (1.10, -.12 - d * .3), (.98, -.62 - d), (.46, -1.02 - d), (-.46, -1.02 - d), (-.98, -.62 - d)], .06, .34, M["graf"], r, bevel=.07, top=.88)
    for k in range(9): s = (k - 4) / 4; y = .02 - .16 * s * s + d * .45; l = .34 if k % 2 else .22; spin2("ds", (s * .88, y + .06), (s * .84, y - l), .065, M["os"], r, .30)
    for k in range(8): s = (k - 3.5) / 3.5; y = -.60 + .34 * s * s - d; l = .28 if k % 2 else .18; spin2("dj", (s * .82, y - .06), (s * .80, y + l), .055, M["os"], r, .26)
    for s in (-1, 1): ochi(M, r, s * .66, .40, .42, .17, True, s * 24); plate("spr", oglinda([(.34, .62), (.92, .72), (1.02, .54), (.44, .46)], s), .40, .56, M["carm"], r, bevel=.03, top=.84); [ball("p", .045 - .006 * k, (s * (.14 + .10 * k), .58 + .05 * k, .42), M["roz2"], r, seg=12) for k in range(3)]
    fuior([(0, .66, .30), (0, 1.02, .50), (0, 1.16, .62), (0, 1.02, .72)], .07, .03, M["os"], r)
def lampa(M, r, s, x):
    fuior([(-s * .74, .30, -.08), (-s * .44, .40, .0), (-s * .16, .38, .04)], .11, .12, M["vie2"], r)
    if x: ars(M, r, oglinda([(-.24, .44), (.14, .48), (.22, .18), (.02, .10), (-.22, .10)], s)); return
    fuior([(-s * .16, .36, .04), (s * .14, .52, .10), (s * .32, .26, .12), (s * .20, -.04, .10), (0, -.24, .08)], .11, .05, M["vie"], r); bol(r, -s * .14, .36, .06, .22, .20, .20, M["graf"], 28); inel_la(M, r, -s * .14, .36, .10, .16, .20, .28, M["os"], 24)
    ball("lum", .24, (0, -.46, .06), M["plasma"], r, (1, 1.15, .9))
    for k in range(6): g = rotit(r, 60 * k + 30, (0, -.46, 0)); plate("g", [(.19, -.045), (.34, -.05), (.38, 0), (.34, .05), (.19, .045)], .0, .22, M["negru"], g, bevel=.015, top=.8)
    for k in (-1, 0, 1): fuior(val(k * .10, -.66, .02, -90 + 16 * k, .34, .06, 6, k), .035, .01, M["roz2"], r)
def dinti(M, r, x):
    if x: ars(M, r, [(-.36, .28), (.36, .30), (.28, .02), (.06, .10), (-.10, .0), (-.30, .04)]); return
    plate("b", [(-.44, .32), (.44, .32), (.50, .08), (.26, -.14), (-.26, -.14), (-.50, .08)], -.12, .18, M["graf"], r, bevel=.05, top=.86); [spin2("d", (q * .16, -.02), (q * .19, l), w, M["os"], r, .08) for q, l, w in ((-2, -.34, .07), (-1, -.60, .09), (0, -.42, .08), (1, -.60, .09), (2, -.34, .07))]; plate("l", [(-.26, .22), (.26, .22), (.20, .12), (-.20, .12)], .17, .21, M["plasma"], r, bevel=.01); [ball("n", .05, (s * .36, .16, .17), M["roz2"], r, seg=14) for s in (-1, 1)]
def raza_inot(M, r, s, x, L, m="vie", l=1.0):
    """Aripioară: raze de os cu membrană între ele."""
    Q = [(s * l * a * math.cos(R(g)), l * a * math.sin(R(g))) for g, a in L]
    for i in range(len(Q) - 1): plate("mb", [(-s * .12, .06), Q[i], ((Q[i][0] + Q[i + 1][0]) * .41, (Q[i][1] + Q[i + 1][1]) * .41), Q[i + 1]], -.03, .03, M[m], r, bevel=.012, top=.98)
    for q in Q: spin2("o", (-s * .12, .06), (q[0] * 1.06, q[1] * 1.06), .05, M["os"], r, .05)
def undita_inot(M, r, s, x):
    fuior([(-s * .72, .10, -.08), (-s * .40, .12, .0), (-s * .14, .08, .04)], .12, .14, M["vie2"], r)
    if x: ars(M, r, oglinda([(-.26, .28), (.08, .32), (.12, .04), (-.26, -.08)], s)); return
    raza_inot(M, r, s, x, ((62, .84), (34, .88), (6, .80), (-24, .84), (-54, .90), (-84, .74))); bol(r, -s * .12, .06, .08, .22, .24, .18, M["graf"], 28); ball("o", .10, (-s * .12, .06, .25), M["roz2"], r, (1, 1, .6))
def peste(M, r, x):
    body("b", [(-.46, .05, .05, 0), (-.30, .24, .18, 0), (.02, .30, .22, 0), (.28, .14, .12, 0), (.40, .05, .05, 0)], M["vie"], r, n=20, m=28); plate("c", [(0, .32), (.26, .62), (.05, .50), (0, .58), (-.05, .50), (-.26, .62)], -.02, .04, M["vie3"], r, bevel=.015); [ball("o", .075, (s * .15, -.20, .15), M["roz2"], r, (1, 1, .7), 18) for s in (-1, 1)]; [plate("a", oglinda([(.22, .08), (.54, .24), (.50, -.10), (.26, -.10)], s), -.02, .04, M["vie3"], r, bevel=.015) for s in (-1, 1)]; [spin2("d", (q * .09, -.38), (q * .10, -.58), .04, M["os"], r, .04) for q in (-1, 0, 1)]


# ---------- Polipul: anemonă cu gura în mijloc ----------
def polip(M, r, op):
    prindere(M, r, (.72, -.44), (1.0, -.86))
    for k in range(18):   # două coroane de tentacule
        a = 20 * k; q = k % 2; P = val(.72 * math.cos(R(a)), .72 * math.sin(R(a)) + .05, -.12 + .10 * q, a + 14 * math.sin(k * 2.2), .92 - .16 * q + .10 * op, .15, 8, k * 1.9); fuior(P, .12 if q else .15, .035, M["vie" if q else "vie2"], r); ball("vf", .075, P[-1], M["roz2"] if q else M["roz"], r, (1, 1, .9), 14)
    bol(r, 0, .05, -.02, .92, .88, .36, M["vie"]); ball("gura", .52, (0, .05, .18), M["plasma"], r, (1, 1, .42))
    for k in range(10):   # buzele se desfac în petale
        g = rotit(r, 36 * k, (0, .05, 0)); d = .04 + .26 * op; plate("bz", [(d, 0), (d + .26, -.13), (.72 + d * .35, -.17), (.84 + d * .35, 0), (.72 + d * .35, .17), (d + .26, .13)], .26 + .015 * (k % 2), .40 + .015 * (k % 2), M["vie3"] if k % 2 else M["graf"], g, bevel=.045, top=.80)
        if k % 2: spin2("dt", (d + .16, 0), (d - .06, 0), .045, M["os"], g, .40)
    for s in (-1, 1): ochi(M, r, s * .56, .66, .24, .11); ochi(M, r, s * .24, .82, .22, .08, False)
def polip_cap(M, r, s, x):
    fuior([(-s * .70, .22, -.08), (-s * .46, .40, .0), (-s * .20, .34, .06)], .15, .16, M["vie2"], r)
    if x: ars(M, r, oglinda([(-.26, .42), (.12, .46), (.20, .16), (.02, .06), (-.24, .06)], s)); return
    fuior([(-s * .20, .34, .06), (s * .04, .30, .10), (s * .06, .10, .10), (0, -.08, .10)], .16, .19, M["vie"], r); body("cp", [(-.40, .12, .10, .06), (-.26, .28, .20, .06), (.04, .32, .24, .06), (.26, .16, .14, .04)], M["vie"], r, n=20, m=30).location = (0, -.16, .02)
    plate("cr", [(-.24, .06), (0, .22), (.24, .06), (.20, -.20), (0, -.32), (-.20, -.20)], .20, .36, M["os"], r, bevel=.04, top=.74); [ball("o", .075, (q * .20, -.32, .22), M["roz2"], r, (1, 1, .7), 18) for q in (-1, 1)]
    for q in (-1, 1): plate("f", oglinda([(.03, -.44), (.17, -.38), (.28, -.62), (.10, -.94), (.14, -.64)], q), .02, .18, M["os"], r, bevel=.03, top=.76)
    ball("g", .10, (0, -.52, .06), M["plasma"], r)
def mugur(M, r, x):
    ball("m", .24, (0, 0, .06), M["plasma"], r, (1, 1, .8))
    for k in range(6): g = rotit(r, 60 * k); plate("p", [(.10, -.10), (.34, -.21), (.56, 0), (.34, .21), (.10, .10)], -.06 + .03 * (k % 2), .20 + .03 * (k % 2), M["vie" if k % 2 else "graf"], g, bevel=.05, top=.70)
    ball("o", .09, (0, 0, .24), M["roz2"], r, seg=18)
def trompa(M, r, x):
    if x: ars(M, r, [(-.26, .30), (.26, .32), (.18, .02), (-.02, .12), (-.20, .0)]); return
    tube("t", [(.46, .14), (.34, .28), (.20, .24), (.08, .29), (-.06, .22), (-.18, .26), (-.32, .19), (-.46, .28), (-.60, .33), (-.64, .24)], M["vie"], r, (0, 0, .02), m=34); ball("g", .22, (0, -.58, .02), M["plasma"], r, (1, .42, 1)); [spin2("d", (.25 * math.cos(R(a)), -.62), (.13 * math.cos(R(a)), -.80), .045, M["os"], r, .02 + .25 * math.sin(R(a))) for a in range(0, 181, 36)]; plate("b", [(-.28, .38), (.28, .38), (.24, .24), (-.24, .24)], .16, .30, M["graf"], r, bevel=.03, top=.8)
def ramura(M, r, p, d, L, g, ad, z, q, lum):
    e = (p[0] + d[0] * L, p[1] + d[1] * L); fuior([(p[0], p[1], z), ((p[0] + e[0]) / 2 + q.uniform(-.06, .06), (p[1] + e[1]) / 2 + q.uniform(-.06, .06), z + .03), (e[0], e[1], z + .05)], g, g * .74, M["os"] if lum else M["vie"], r)
    if ad == 0: ball("v", g * 1.5, (e[0], e[1], z + .06), M["roz2"], r, seg=14); return
    for s in (-1, 1): a = s * q.uniform(.38, .66); c, n = math.cos(a), math.sin(a); ramura(M, r, e, (d[0] * c - d[1] * n, d[0] * n + d[1] * c), L * q.uniform(.66, .80), g * .72, ad - 1, z + .04, q, lum)
def coral_(M, r, s, x, seed, k=1.0):
    fuior([(-s * .74 * k, .10, -.08), (-s * .42, .10, .0), (-s * .16, .02, .04)], .13, .16, M["vie2"], r)
    if x: ars(M, r, oglinda([(-.26, .30), (.08, .34), (.14, .04), (-.26, -.08)], s)); return
    q = random.Random(seed); [ramura(M, r, (-s * .10, .02), (s * math.cos(R(a)), math.sin(R(a))), l * k, .085, 2, .02, q, t) for a, l, t in ((66, .36, 0), (14, .34, 1), (-40, .38, 0), (-88, .34, 1))]; bol(r, -s * .10, .02, .06, .24, .24, .20, M["graf"], 28); ball("o", .11, (-s * .10, .02, .24), M["plasma"], r, (1, 1, .6))


# ---------- Molia: aripi cu ochi ----------
def neted(P, k=2):
    """Taie colțurile unui contur (Chaikin), ca să pară crescut, nu decupat."""
    for _ in range(k): P = [q for i in range(len(P)) for a, b in ((P[i], P[(i + 1) % len(P)]),) for q in ((a[0] * .78 + b[0] * .22, a[1] * .78 + b[1] * .22), (a[0] * .22 + b[0] * .78, a[1] * .22 + b[1] * .78))]
    return P
def aripa_(M, r, s, P, ox, oy, q, m="vie", z=0.0):
    P = neted(P)
    c = (sum(a for a, _ in P) / len(P), sum(b for _, b in P) / len(P)); plate("a", oglinda(P, s), z - .05, z + .04, M["graf"], r, bevel=.025, top=.98); plate("i", oglinda([(c[0] + (a - c[0]) * .86, c[1] + (b - c[1]) * .86) for a, b in P], s), z + .03, z + .07, M[m], r, bevel=.015, top=.97); inel_la(M, r, s * ox, oy, q * .72, q, z + .05, z + .13, M["os"], 30); ball("oc", q * .62, (s * ox, oy, z + .07), M["plasma"], r, (1, 1, .4), 26); ball("p", q * .26, (s * ox, oy, z + .07 + q * .20), M["negru"], r, (1, 1, .5), 16)
def molie(M, r, op):
    prindere(M, r, (.40, -.30), (.86, -.60)); d = 7 * op
    for s in (-1, 1):
        g = empty("g", r); g.rotation_euler = (0, 0, R(s * d)); aripa_(M, g, s, [(.16, .30), (.50, 1.04), (1.02, 1.40), (1.62, 1.54), (1.80, 1.36), (1.62, .98), (1.70, .62), (1.40, .52), (1.38, .20), (.96, .10), (.20, -.06)], 1.16, .84, .26); h = empty("h", r); h.rotation_euler = (0, 0, R(-s * d)); aripa_(M, h, s, [(.14, .02), (.92, .06), (1.36, -.14), (1.42, -.46), (1.14, -.58), (1.16, -.92), (.90, -1.24), (.72, -.92), (.32, -.60)], .88, -.42, .19, "vie2", -.05)
        for a, b in (((.30, .34), (1.52, 1.20)), ((.34, .22), (1.52, .64))): fir(M, g, (s * a[0], a[1]), (s * b[0], b[1]), .022, .075, M["os"], .02)
        fuior([(s * .10, .92, .16), (s * .22, 1.24, .20), (s * .48, 1.46, .18), (s * .74, 1.44, .14)], .05, .02, M["os"], r); [spin2("pf", (s * (.16 + .13 * k), 1.12 + .085 * k), (s * (.06 + .15 * k), 1.34 + .10 * k), .022, M["roz"], r, .17) for k in range(4)]
    body("ab", [(-1.04, .06, .06, 0), (-.80, .20, .18, 0), (-.40, .28, .24, 0), (-.06, .26, .22, 0)], M["vie2"], r, n=26, m=32); [tube("in", [(y - .05, .27 - abs(y + .45) * .16), (y, .305 - abs(y + .45) * .16), (y + .05, .27 - abs(y + .45) * .16)], M["os"], r, (0, 0, .0), m=32, cap=False) for y in (-.22, -.46, -.68)]
    bol(r, 0, .34, .08, .42, .48, .34, M["graf"]); ball("miez", .20 + .05 * op, (0, .30, .36), M["plasma"], r, (1, 1.2, .6))
    for s in (-1, 1): k = .10 * op; plate("cl", oglinda([(.01 + k, .74), (.26 + k, .62), (.36 + k, .30), (.24 + k, -.02), (.01 + k, -.12)], s), .36, .52, M["carm"], r, bevel=.04, top=.82)
    bol(r, 0, .86, .14, .26, .22, .22, M["vie"], 32); [ochi(M, r, s * .15, .90, .30, .085, False) for s in (-1, 1)]
def molie_aripa(M, r, s, x):
    fuior([(-s * .72, .16, -.08), (-s * .44, .18, .0), (-s * .20, .16, .04)], .10, .12, M["vie2"], r)
    if x: ars(M, r, oglinda([(-.26, .34), (.12, .38), (.18, .08), (.0, .0), (-.24, -.04)], s)); return
    aripa_(M, r, s, [(-.22, .28), (.06, .78), (.60, .94), (.74, .66), (.56, .40), (.66, .10), (.46, -.08), (.58, -.40), (.42, -.92), (.16, -.80), (-.06, -.64), (-.20, -.20)], .26, .34, .23, "vie", .02); inel_la(M, r, s * .20, -.38, .10, .16, .05, .13, M["os"], 24); ball("o2", .10, (s * .20, -.38, .08), M["roz2"], r, (1, 1, .5), 18); bol(r, -s * .18, .14, .08, .16, .24, .16, M["graf"], 26)
def masca(M, r, x):
    if x: ars(M, r, [(-.28, .30), (.28, .32), (.20, .02), (.0, .12), (-.20, .0)]); return
    plate("m", [(-.40, .36), (-.14, .44), (0, .36), (.14, .44), (.40, .36), (.36, -.04), (.16, -.42), (0, -.62), (-.16, -.42), (-.36, -.04)], -.06, .22, M["os"], r, bevel=.06, top=.80); [plate("o", oglinda([(.06, .10), (.28, .24), (.30, .08), (.12, -.04)], s), .20, .25, M["plasma"], r, bevel=.012) for s in (-1, 1)]; [spin2("f", (s * .11, -.42), (s * .20, -.82), .06, M["graf"], r, .04) for s in (-1, 1)]; plate("l", [(-.03, .04), (.03, .04), (.02, -.40), (-.02, -.40)], .19, .235, M["carm"], r, bevel=.008)
def trena(M, r, s, x):
    if x: ars(M, r, oglinda([(-.18, .30), (.14, .30), (.12, .04), (-.08, .06)], s)); return
    plate("t", oglinda([(-.16, .42), (.16, .42), (.22, .06), (.12, -.34), (.26, -.66), (.12, -.92), (-.06, -.70), (-.02, -.36), (-.14, .04)], s), -.05, .06, M["graf"], r, bevel=.03, top=.92); plate("i", oglinda([(-.09, .34), (.10, .34), (.14, .04), (.05, -.34), (.02, -.34), (-.07, .04)], s), .05, .10, M["vie"], r, bevel=.02); inel_la(M, r, s * .10, -.70, .07, .12, .05, .12, M["os"], 20); ball("o", .07, (s * .10, -.70, .08), M["roz2"], r, seg=16); ball("o1", .09, (0, .22, .12), M["roz2"], r, (1, 1, .6), 18)
def cocon(M, r, x):
    body("c", [(-.50, .05, .05, 0), (-.34, .22, .20, 0), (.0, .33, .28, 0), (.32, .22, .20, 0), (.48, .05, .05, 0)], M["os"], r, n=22, m=30); [tube("f", [(y - .035, .33 - abs(y) * .30), (y, .375 - abs(y) * .30), (y + .035, .33 - abs(y) * .30)], M["vie"], r, m=30, cap=False) for y in (-.30, -.10, .10, .30)]; plate("cr", [(-.05, .30), (.05, .22), (.10, -.02), (.02, -.32), (-.06, -.10), (-.02, .06)], .24, .36, M["plasma"], r, bevel=.02)


# ---------- Mama Recifului (325): scoică uriașă cu perlă ----------
def scoica(M, r, s, dy, n=9, z=.08):
    """O valvă: coaste în evantai."""
    for k in range(n):
        a = R(180 * (k + .5) / n); w = math.pi / n * .56; l = 1.22 + .10 * math.sin(a); P = [(.20 * math.cos(a), .10 * math.sin(a)), (l * math.cos(a - w) * 1.12, l * math.sin(a - w) * .86), ((l + .10) * math.cos(a) * 1.12, (l + .10) * math.sin(a) * .86), (l * math.cos(a + w) * 1.12, l * math.sin(a + w) * .86)]
        plate("cs", [(x, s * y + dy) for x, y in P], z + .02 * (k % 2), z + .24 + .05 * (k % 2), M["graf"] if k % 2 else M["os"], r, bevel=.05, top=.86); ball("v", .06, ((l + .02) * math.cos(a) * 1.12, s * (l + .02) * math.sin(a) * .86 + dy, z + .24), M["roz2"], r, seg=14)
def recif(M, r, op):
    prindere(M, r, (.80, -.40), (1.14, -.80)); q = random.Random(4); d = .12 + .22 * op
    for a in (108, 84, 60, 132, 156, 24): c = math.cos(R(a)); ramura(M, r, (c * .95, .55 + .35 * abs(math.sin(R(a)))), (c, math.sin(R(a))), .36, .09, 2, -.16, q, a % 24 == 0)
    bol(r, 0, .06, -.06, 1.18, .74, .24, M["vie"]); ball("perla", .40 + .04 * op, (0, .04, .16), M["plasma"], r, (1, 1, .72)); 
    for s in (-1, 1): fuior([(s * 1.18, .02, .10), (s * .90, .22, .20), (s * .52, .18, .24), (s * .46, -.10, .24), (s * .88, -.16, .20), (s * 1.16, .0, .10)], .06, .06, M["vie3"], r); ochi(M, r, s * .80, .04, .20, .14)
    scoica(M, r, 1, .20 + d); scoica(M, r, -1, -.12 - d)
    for s in (-1, 1): bol(r, s * 1.22, .04, .06, .24, .26, .22, M["graf"], 30); ball("l", .10, (s * 1.22, .04, .26), M["roz2"], r, (1, 1, .6), 18)
def recif_cleste(M, r, s, x):
    if x: ars(M, r, oglinda([(-.22, .32), (.18, .34), (.16, .04), (-.02, .10), (-.18, .0)], s)); return
    fuior([(-s * .06, .52, -.02), (s * .06, .30, .04), (0, .10, .06)], .14, .16, M["vie2"], r); plate("c", oglinda([(-.24, .20), (.10, .30), (.36, .08), (.38, -.34), (.14, -.86), (.18, -.40), (.06, -.18), (-.06, -.30), (-.14, -.72), (-.28, -.24)], s), -.08, .20, M["graf"], r, bevel=.05, top=.84); plate("l", oglinda([(.24, .04), (.29, .0), (.30, -.32), (.24, -.50), (.24, -.30)], s), .19, .22, M["roz2"], r, bevel=.004); ball("o", .10, (0, .08, .20), M["plasma"], r, (1, 1, .6), 20)
def limba(M, r, x):
    if x: ars(M, r, [(-.32, .32), (.32, .34), (.24, .02), (.0, .12), (-.22, .0)]); return
    bol(r, 0, .18, .0, .40, .26, .24, M["vie"], 36); fuior([(0, .20, .10), (0, -.10, .14), (.06, -.34, .14), (-.02, -.54, .12)], .16, .08, M["vie3"], r); ball("m", .19, (0, -.66, .10), M["plasma"], r, (1, 1.1, .9)); [plate("d", oglinda([(.20, .20), (.42, .24), (.44, -.12), (.24, -.44), (.28, -.10)], s), .04, .22, M["os"], r, bevel=.035, top=.76) for s in (-1, 1)]; [fuior(val(k * .12, -.76, .06, -90 + 24 * k, .20, .05, 5, k), .028, .01, M["roz2"], r) for k in (-1, 0, 1)]


# ---------- Krakenul (350) ----------
def calmar(M, r, op):
    prindere(M, r, (.70, -.40), (1.10, -.76))
    for k in range(8):
        s = (k - 3.5) / 3.5; P = val(s * .70, -.34, -.10 + .03 * (k % 3), -90 + s * 64 + (6 * op if s > 0 else -6 * op), 1.12 + .10 * (k % 2), .20, 10, k * 1.4, 6.0); fuior(P, .15, .025, M["vie" if k % 2 else "vie2"], r); ventuze(M, r, P, 7, .045)
    plate("mt", [(-.62, .20), (-.74, .74), (-.56, 1.20), (-.24, 1.62), (0, 1.80), (.24, 1.62), (.56, 1.20), (.74, .74), (.62, .20)], -.10, .04, M["vie2"], r, bevel=.03)
    body("man", [(-.50, .40, .22, 0), (-.20, .70, .34, 0), (.30, .74, .38, 0), (.90, .54, .32, 0), (1.40, .24, .18, 0), (1.62, .04, .04, 0)], M["vie"], r, n=36, m=48, e=2.3)
    for k in range(4): y = .34 + .30 * k; w = .52 - .10 * k; plate("cr", [(-w, y + .08), (0, y + .28), (w, y + .08), (w * .8, y - .06), (0, y + .10), (-w * .8, y - .06)], .28 - .03 * k, .46 - .03 * k, M["graf"] if k % 2 else M["os"], r, bevel=.035, top=.82)
    for s in (-1, 1): plate("ar", oglinda([(.56, .92), (1.16, 1.20), (1.22, .80), (.86, .44), (.66, .40)], s), -.08, .02, M["vie3"], r, bevel=.02, top=.96); ochi(M, r, s * .56, -.02, .24, .22, True, -s * 12); plate("sp", oglinda([(.28, .22), (.80, .34), (.92, .14), (.34, .08)], s), .28, .50, M["graf"], r, bevel=.04, top=.80)
    ball("gura", .30 + .05 * op, (0, -.34, .18), M["plasma"], r, (1, 1, .5))
    for k in range(6): g = rotit(r, 60 * k + 30, (0, -.34, 0)); d = .03 + .16 * op; plate("ci", [(d, 0), (d + .22, -.12), (d + .36, 0), (d + .22, .12)], .26, .38, M["os"], g, bevel=.025, top=.76)
def calmar_brat(M, r, s, x):
    fuior([(-s * .92, .16, -.10), (-s * .56, .26, -.02), (-s * .24, .24, .04)], .14, .16, M["vie2"], r)
    if x: ars(M, r, oglinda([(-.36, .38), (.04, .42), (.14, .12), (-.06, .04), (-.36, .02)], s)); return
    P = [(-s * .24, .24, .04), (s * .10, .46, .08), (s * .40, .28, .10), (s * .42, -.08, .10), (s * .16, -.34, .10), (s * .10, -.62, .10)]; fuior(P, .18, .11, M["vie"], r); ventuze(M, r, P, 8, .055)
    plate("mc", [(-.30 + s * .10, -.52), (s * .10, -.42), (.30 + s * .10, -.52), (.34 + s * .10, -.80), (s * .10, -1.02), (-.34 + s * .10, -.80)], .02, .22, M["graf"], r, bevel=.05, top=.84); [ball("v", .07, (s * .10 + a, b, .22), M["roz2"], r, (1, 1, .6), 16) for a, b in ((-.16, -.66), (.16, -.66), (0, -.84), (0, -.58))]; [spin2("g", (s * .10 + q * .30, -.70), (s * .10 + q * .52, -.98), .06, M["os"], r, .08) for q in (-1, 1)]; bol(r, -s * .22, .24, .10, .22, .22, .20, M["graf"], 28); inel_la(M, r, -s * .22, .24, .10, .16, .24, .33, M["os"], 24)
def calmar_cioc(M, r, x):
    if x: ars(M, r, [(-.32, .32), (.32, .34), (.24, .02), (.0, .12), (-.22, .0)]); return
    bol(r, 0, .20, .0, .42, .28, .26, M["vie"], 36); [plate("c", oglinda([(.02, .20), (.30, .26), (.40, -.04), (.26, -.44), (.03, -.80)], s), .04, .28, M["graf"], r, bevel=.06, top=.74) for s in (-1, 1)]; plate("l", [(-.03, .10), (.03, .10), (.015, -.66), (-.015, -.66)], .10, .27, M["roz2"], r, bevel=.004); [ball("o", .065, (s * .32, .26, .18), M["roz2"], r, seg=16) for s in (-1, 1)]
def ventuza(M, r, x):
    tube("v", [(-.10, .28), (-.06, .46), (.08, .50), (.16, .44), (.10, .32), (.0, .24)], M["vie"], r, axis="Z", m=40, cap=False); ball("m", .27, (0, 0, .0), M["plasma"], r, (1, 1, .5)); [spin2("d", (.42 * math.cos(R(a)), .42 * math.sin(R(a))), (.17 * math.cos(R(a)), .17 * math.sin(R(a))), .045, M["os"], r, .14) for a in range(0, 360, 45)]; [ball("l", .04, (.50 * math.cos(R(a)), .50 * math.sin(R(a)), .06), M["roz2"], r, seg=12) for a in range(22, 360, 90)]


# ---------- Inimile gemene (375) ----------
def inimi(M, r, op):
    prindere(M, r, (.30, -.40), (.70, -.90))
    for k in range(10): a = 36 * k + 18; fuior(val(.62 * math.cos(R(a)), .62 * math.sin(R(a)), -.08, a, .62, .12, 7, k * 2.1), .09, .03, M["vie2" if k % 2 else "vie"], r)
    bol(r, 0, 0, -.04, .80, .80, .34, M["vie2"]); inel_la(M, r, 0, 0, .58, .78, .06, .28, M["graf"], 12); ball("m", .54, (0, 0, .10), M["plasma"], r, (1, 1, .50))
    for k in range(6):
        g = rotit(r, 60 * k); d = .02 + .24 * op; plate("sf", [(d, 0), (d + .30, -.18), (.62 + d * .4, -.24), (.70 + d * .4, 0), (.62 + d * .4, .24), (d + .30, .18)], .26, .40, M["os"] if k % 2 else M["graf"], g, bevel=.04, top=.80); ball("l", .055, (.66 + d * .4, 0, .38), M["roz2"], g, seg=14)
    for s in (-1, 1): fuior([(s * .20, .60, .10), (s * .34, .96, .12), (s * .20, 1.20, .06)], .14, .10, M["vie"], r); tube("t", [(.0, .10), (.02, .17), (.12, .17), (.14, .10)], M["os"], r, (s * .18, 1.16, .06), m=22); ball("v", .10, (s * .18, 1.30, .06), M["roz2"], r, seg=16)
def inima(M, r, x):
    for s in (-1, 1): o = bol(r, s * .20, .12, .0, .42, .46, .34, M["vie"], 40); o.rotation_euler = (0, 0, R(s * 18))
    body("vf", [(-.76, .03, .03, 0), (-.50, .22, .18, 0), (-.16, .44, .30, 0), (.10, .46, .30, 0)], M["vie"], r, n=20, m=36); [fuior([(s * .12, .44, .06), (s * .20, .70, .10), (s * .42, .84, .06)], .12, .09, M["vie3"], r) for s in (-1, 1)]; fuior([(.02, .50, .10), (-.02, .78, .10), (.0, .98, .06)], .12, .09, M["vie2"], r); ball("m", .20, (0, .02, .28), M["plasma"], r, (1, 1.3, .6)); inel_la(M, r, 0, .02, .22, .32, .24, .38, M["os"], 9)
    for P in ([(.10, -.16, .30), (.26, -.10, .32), (.44, .06, .28)], [(-.08, -.20, .30), (-.28, -.16, .30), (-.40, .02, .28)], [(0, -.24, .30), (.04, -.44, .24), (0, -.62, .14)]): fuior(P, .03, .016, M["roz2"], r)
def vena(M, r, s, x):
    if x: ars(M, r, oglinda([(-.18, .30), (.14, .30), (.12, .04), (-.08, .06)], s)); return
    P = [(0, .46, .0), (s * .10, .20, .06), (-s * .04, -.08, .08), (s * .08, -.36, .08)]; fuior(P, .16, .13, M["vie"], r); [inel_la(M, r, a, b, .13, .19, .02, .20, M["os"], 24) for a, b in ((s * .08, .16), (s * .02, -.18))]; ball("b", .19, (s * .08, -.50, .08), M["plasma"], r, (1, 1.2, .9)); [spin2("k", (s * .08 + q * .15, -.44), (s * .08 + q * .16, -.84), .05, M["os"], r, .06) for q in (-1, 1)]


# ---------- Nebuloasa Vie (400): un ochi cât un nor ----------
def nebuloasa(M, r, op):
    prindere(M, r, (.70, -.60), (1.06, -.98), .06)
    for k in range(14):
        a = 360 / 14 * k + 12; q = k % 2; P = val(.98 * math.cos(R(a)), .98 * math.sin(R(a)), -.14 + .04 * q, a, .86 - .12 * q, .20, 9, k * 1.3 + 1.4 * op, 5.0); fuior(P, .16 if q else .12, .03, M["vie" if q else "vie3"], r); ball("v", .065, P[-1], M["roz2"], r, seg=14)
    inelul(M, r, .92, 1.22, -.14, .16, M["vie"], 64); inelul(M, r, 1.02, 1.09, .15, .19, M["roz"], 64); bol(r, 0, 0, -.06, .98, .98, .34, M["negru"]); ball("alb", .74, (0, 0, .06), M["vie3"], r, (1.12, .92, .42)); inel_la(M, r, 0, 0, .30 + .10 * op, .52, .30, .40, M["plasma"], 60); ball("pp", .30 + .10 * op, (0, 0, .30), M["negru"], r, (.62 + .3 * op, 1.0, .40)); ball("sc", .07, (-.16, .18, .46), M["roz2"], r, seg=16)
    # pleoapele: patru perechi de solzi care se ridică
    for s in (-1, 1):
        for k in range(5): t = (k - 2) / 2; y = s * (.44 + .20 * op - .15 * t * t); g = empty("g", r, (t * .74, y, 0)); g.rotation_euler = (0, 0, R(-t * 34 * s)); plate("pl", [(-.22, s * .34), (0, s * .52), (.22, s * .34), (.17, -s * .02), (0, -s * .12), (-.17, -s * .02)], .36 + .02 * (k % 2), .52 + .02 * (k % 2), M["os"] if k % 2 else M["graf"], g, bevel=.04, top=.80)
    for k in range(10): a = 36 * k + 18; spin2("cor", (1.16 * math.cos(R(a)), 1.16 * math.sin(R(a))), (1.52 * math.cos(R(a + 8)), 1.52 * math.sin(R(a + 8))), .10, M["os"], r, .06)
def voal(M, r, s, x):
    fuior([(-s * .96, .10, -.10), (-s * .56, .14, -.02), (-s * .24, .10, .04)], .13, .15, M["vie2"], r)
    if x: ars(M, r, oglinda([(-.36, .30), (.06, .36), (.14, .06), (-.36, -.10)], s)); return
    raza_inot(M, r, s, x, ((86, .92), (60, 1.02), (34, .92), (8, .98), (-20, .92), (-48, 1.06), (-76, 1.02), (-102, .84)), "vie"); bol(r, -s * .14, .06, .08, .28, .30, .22, M["graf"], 32); ochi(M, r, -s * .14, .06, .28, .14); [ball("p", .07, (s * a, b, .06), M["roz2"], r, (1, 1, .5), 16) for a, b in ((.42, .48), (.56, .10), (.44, -.36), (.16, -.62))]
def nerv(M, r, s, x):
    if x: ars(M, r, oglinda([(-.24, .32), (.18, .34), (.18, .04), (-.02, .10), (-.20, .0)], s)); return
    [fuior(val(q * .10, .10, .04, -90 + 20 * q, .78 - .10 * abs(q), .10, 8, q * 2 + 1), .085, .018, M["vie" if q else "vie3"], r) for q in (-1, 0, 1)]; ball("c", .24, (0, .18, .06), M["graf"], r, (1, 1, .8)); [plate("d", [(.20, -.07), (.20, .07), (.42, 0)], -.02, .12, M["os"], rotit(r, a, (0, .18, 0)), bevel=.015, top=.8) for a in (0, 60, 120, 180)]; ball("o", .13, (0, .18, .22), M["plasma"], r, (1, 1, .6), 22)
def neb_spin(M, r, x):
    if x: ars(M, r, [(-.32, .32), (.32, .34), (.24, .02), (.0, .12), (-.22, .0)]); return
    bol(r, 0, .24, .0, .40, .28, .26, M["vie"], 36); spin2("k", (0, .24), (0, -1.00), .20, M["os"], r, .12); [plate("a", oglinda([(.14, .10), (.36, .18), (.42, -.20), (.20, -.60), (.26, -.20)], s), .0, .18, M["graf"], r, bevel=.03, top=.82) for s in (-1, 1)]; ball("o", .12, (0, .28, .24), M["plasma"], r, (1, 1, .6), 22); plate("l", [(-.022, .04), (.022, .04), (.0, -.78)], .24, .29, M["roz2"], r, bevel=.003)
def celula(M, r, x):
    tube("m", [(-.06, .40), (-.02, .52), (.06, .54), (.11, .48), (.08, .40)], M["vie"], r, axis="Z", m=44, cap=False); bol(r, 0, 0, -.04, .42, .42, .16, M["vie2"], 32); ball("n", .21, (.04, -.02, .10), M["plasma"], r, (1, 1, .7)); [ball("o", .06, (.32 * math.cos(R(a)), .32 * math.sin(R(a)), .08), M["roz2"], r, seg=14) for a in (30, 140, 200, 290)]; [fuior(val(.50 * math.cos(R(a)), .50 * math.sin(R(a)), .02, a, .16, .04, 4, a), .035, .012, M["vie3"], r) for a in range(0, 360, 45)]


F4_ = {
    "clopot": ((clopot, 3.5, 3.4, (0, .30)), {**per("brat", clopot_brat, 1.5, 1.8, (0, -.18)), "coroana": (coroana, 1.1, 1.4, (0, -.10)), "icra": (icra, 1.4, 1.4, (0, 0)), **per("cirus", cirus, .9, 1.6, (0, -.18))}),
    "undita": ((undita, 3.4, 3.1, (0, .16)), {**per("lampa", lampa, 1.5, 1.9, (0, -.18)), "dinti": (dinti, 1.2, 1.2, (0, -.14)), **per("inot", undita_inot, 1.9, 2.0, (0, 0)), "peste": (peste, 1.3, 1.4, (0, 0))}),
    "polip": ((polip, 3.8, 3.7, (0, .05)), {**per("cap", polip_cap, 1.5, 1.8, (0, -.22)), "mugur": (mugur, 1.3, 1.3, (0, 0)), "trompa": (trompa, .9, 1.5, (0, -.14)), **per("coral", lambda M, r, s, x: coral_(M, r, s, x, 7, .92), 2.0, 2.0, (0, -.02))}),
    "molie": ((molie, 3.8, 3.0, (0, .22)), {**per("aripa", molie_aripa, 1.7, 2.0, (0, 0)), "masca": (masca, 1.0, 1.5, (0, -.18)), **per("trena", trena, .8, 1.6, (0, -.24)), "cocon": (cocon, 1.1, 1.2, (0, 0))}),
    "recif": ((recif, 3.7, 3.4, (0, .34)), {**per("coral", lambda M, r, s, x: coral_(M, r, s, x, 11, 1.04), 2.2, 2.2, (0, 0)), **per("cleste", recif_cleste, 1.0, 1.6, (0, -.16)), "limba": (limba, 1.1, 1.6, (0, -.24))}),
    "calmar": ((calmar, 3.8, 3.7, (0, .14)), {**per("brat", calmar_brat, 2.1, 1.9, (0, -.26)), "cioc": (calmar_cioc, 1.1, 1.5, (0, -.18)), "ventuza": (ventuza, 1.2, 1.2, (0, 0))}),
    "inimi": ((inimi, 2.9, 2.9, (0, .06)), {"inima": (inima, 1.6, 2.1, (0, .12)), **per("vena", vena, .8, 1.6, (0, -.18))}),
    "nebuloasa": ((nebuloasa, 3.9, 3.9, (0, 0)), {**per("voal", voal, 2.4, 2.3, (0, 0)), **per("nerv", nerv, 1.1, 1.5, (0, -.18)), "tepusa": (neb_spin, 1.1, 1.8, (0, -.26)), "celula": (celula, 1.5, 1.5, (0, 0))}),
}
if __name__ == "__main__": randeaza(F4_, pal)
