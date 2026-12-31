"""Cele 13 nave care se cumpără sau se câștigă. python3 nave.py <iesire> <nava> [cadre „b,o …”]
Fiecare are alt contur, alte culori și alt fel de a se deschide. Piesele de la treptele 5, 10, 15 și 20 sunt un strat separat, `plus_<treapta>_<viraj>`."""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

W, H, BANKS, OPENS, MAX_BANK, PITCH = 136, 144, 15, 4, 34.0, -16.0
lerp = lambda a, b, t: a + (b - a) * t


class Nava:
    """Schelet comun: ruliu, piese care se mișcă la deschidere, țevi, motoare, ancore."""
    def __init__(s, corp, aripa, accent, inchis="#2b313d", auriu="#d9a24a", lumina="#4fe3ff", miez=None, metal=.4, rough=.26):
        s.root = empty("root"); s.roll = empty("roll", s.root); s.T = []; s.mis = []; s.tunuri = []; s.motoare = []; s.varfuri = []; s.bot = (0, 1.86, 0); s.miezul = (0, -.5, .35); s.plus = dict(tun=(.30, .75, .12), arip=(.42, -1.05, .10), jet=(.45, -1.0, .0), creasta=(-.55, .42)); s.sar = 1.0
        s.corp = hull("corp", corp, metal=metal, rough=rough, panel=.40, wear=.35, line=.62); s.ar = hull("aripa", aripa, metal=metal + .08, rough=rough + .02, panel=.30, wear=.4, line=.62, seed=.07); s.acc = hull("accent", accent, metal=.5, rough=.24, panel=.30, wear=.16, line=.5, seed=.2); s.inc = hull("grafit", inchis, metal=.85, rough=.34, panel=.22, wear=.7, line=.6, seed=.13)
        s.aur = plain("auriu", auriu, 1, .24); s.otel = plain("otel", "#8d99ac", 1, .3); s.sticla = plain("cabina", "#04131f", .25, .04, 1); s.lum = glow("lumina", lumina, 5.0); s.miez = glow("miez", miez or lumina, 4.2)
    def misca(s, o, dl=(0, 0, 0), dr=(0, 0, 0), viraj=0.0):
        """Piesa `o`: cât se deplasează și se rotește (grade) la deschidere completă și cât înclină în viraj."""
        s.mis.append((o, tuple(o.location), tuple(dl), tuple(dr), viraj)); return o
    def cabina(s, y0, y1, w, z, rama=True):
        L = y1 - y0
        if rama: body("rama", [(y0, .02, .02, z), (y0 + L * .1, w * .8, .09, z), (y0 + L * .4, w * 1.18, .125, z - .02), (y0 + L * .78, w * .8, .10, z - .06), (y1, .02, .02, z - .09)], s.aur, s.roll, n=24, m=26, e=2.1)
        body("sticla", [(y0 + L * .05, .02, .02, z + .03), (y0 + L * .14, w * .72, .085, z + .03), (y0 + L * .42, w, .145, z + .01), (y0 + L * .76, w * .66, .11, z - .035), (y1 - L * .05, .015, .015, z - .075)], s.sticla, s.roll, n=24, m=26, e=2.0)
    def motor(s, x, y, r, z=.03, lung=.7, par=None):
        p = par or s.roll; at = (x, 0, z); tube("motor", [(y + lung, r * .62), (y + lung * .85, r), (y + lung * .4, r * 1.12), (y + .08, r), (y, r * .9), (y, r * .7), (y + .1, r * .62)], s.inc, p, at); tube("inel", [(y + lung * .42, r * 1.16), (y + lung * .38, r * 1.24), (y + lung * .30, r * 1.24), (y + lung * .27, r * 1.15)], s.aur, p, at); tube("jar", [(y + .08, r * .64), (y + .07, .02)], s.miez, p, at); s.motoare.append((p, (x, y, z)))
    def tun(s, x, y, z, par=None, L=.52, r=.05, carcasa=True):
        p = par or s.roll; at = (x, y, z)
        if carcasa: body("carcasa", [(-.62, .02, .02, 0), (-.55, r * 1.6, r * 1.6, 0), (-.2, r * 2.1, r * 2.1, 0), (.1, r * 1.8, r * 1.9, 0), (.2, r * 1.2, r * 1.3, 0)], s.inc, p, n=18, m=22, e=2.6).location = (x, y, z - .02)
        s.T.append(tube("teava", [(-.10, r), (L * .65, r * .95), (L * .7, r * 1.25), (L * .96, r * 1.25), (L, r * .9), (L, r * .45), (L * .88, r * .4)], s.otel, p, at)); s.T.append(tube("teava2", [(L * .2, r * 1.15), (L * .23, r * 1.35), (L * .4, r * 1.35), (L * .43, r * 1.15)], s.aur, p, at)); s.tunuri.append((p, (x, y + L, z)))
    def aripi(s, prof, bal, dl, dr, mat=None, muchie=None, viraj=0.0, nume="ar"):
        """Pereche de aripi prinse la balamaua `bal`; întoarce cele două goluri, ca să se prindă și altele de ele."""
        r = []
        for q in (-1, 1):
            g = empty(f"{nume}{q}", s.roll, (q * bal[0], bal[1], 0)); w = lambda p, m, n: wing(n, [(x - bal[0], a - bal[1], b - bal[1], t, z) for x, a, b, t, z in p], m, g, side=q)
            w(prof, mat or s.ar, nume)
            if muchie: w([(x, a + .012, lerp(a, b, muchie), t * 1.18, z) for x, a, b, t, z in prof], s.acc, nume + "m")
            s.misca(g, (q * dl[0], dl[1], dl[2] if len(dl) > 2 else .03), (0, -q * 5, q * dr), 0); r.append((q, g, lambda x, y, q=q: (q * (x - bal[0]), y - bal[1])))
        return r
    def placa(s, g, pct, z0, z1, mat, **k): q, e, l = g; return plate("p", [l(x, y) for x, y in pct], z0, z1, mat, e, **k)
    def sim(s, pct, z0, z1, mat, par=None, **k):
        for q in (-1, 1): plate("s", [(q * x, y) for x, y in pct], z0, z1, mat, par or s.roll, **k)
    def creasta(s, pct, z0, z1, mat, dx=.17, rot=28, **k):
        """Două capace care se desfac și descoperă miezul."""
        for q in (-1, 1): g = empty(f"cr{q}", s.roll); plate("cr", [(q * x, y) for x, y in pct], z0, z1, mat, g, **k); s.misca(g, (q * dx, -.03, 0), (0, q * rot, 0))


def viespea():
    n = Nava("#e8b224", "#2a2c33", "#17191f", lumina="#b8ff5a", auriu="#f2c53d", metal=.35); r = n.roll
    body("f", [(-1.55, .03, .03, .0), (-1.35, .13, .12, .01), (-1.0, .24, .22, .03), (-.6, .20, .20, .04), (-.28, .13, .15, .04), (.05, .22, .24, .04), (.5, .20, .22, .02), (1.05, .10, .11, -.01), (1.6, .035, .04, -.03), (2.0, .008, .01, -.04)], n.corp, r)
    for y in (-1.28, -1.08, -.88, -.68): body("dunga", [(y - .05, .02, .02, .03), (y - .04, .262 - abs(y + .95) * .20, .25 - abs(y + .95) * .20, .035), (y + .04, .262 - abs(y + .95) * .20, .25 - abs(y + .95) * .20, .035), (y + .05, .02, .02, .03)], n.acc, r, n=10, m=28)
    n.cabina(.10, .85, .11, .20, rama=False); n.sim([(.10, .55), (.17, .52), (.24, .18), (.17, .06), (.13, .1)], .16, .24, n.acc, bevel=.015)
    for q, g, l in n.aripi([(.10, .42, .06, .05, .06), (.5, .52, .10, .035, .05), (1.0, .50, .16, .024, .03), (1.42, .30, .20, .01, .01)], (.14, .22), (.10, .10), 16, muchie=.22): plate("lin", [l(.35, .30), l(1.12, .34), l(1.12, .305), l(.35, .25)], .085, .10, n.lum, g, bevel=.003); n.varfuri.append((g, (*l(1.42, .22), 0)))
    for q, g, l in n.aripi([(.10, -.18, -.46, .045, .03), (.45, -.38, -.72, .032, .02), (.86, -.82, -1.10, .02, .0), (1.10, -1.18, -1.28, .008, -.01)], (.14, -.32), (.10, -.10), -20, mat=n.corp, muchie=.25, nume="spate"): plate("lin", [l(.32, -.44), l(.78, -.88), l(.78, -.92), l(.32, -.50)], .055, .07, n.lum, g, bevel=.003)
    for q in (-1, 1): n.tun(q * .36, .40, .02, L=.62, r=.036); n.motor(q * .20, -.62, .085, z=-.02, lung=.45)
    n.miezul = (0, -.28, .2); body("miez", [(-.44, .01, .01, .10), (-.36, .07, .07, .12), (-.22, .07, .07, .12), (-.14, .01, .01, .1)], n.miez, r, n=14, m=18); n.creasta([(.01, -.08), (.09, -.12), (.10, -.42), (.01, -.48)], .16, .25, n.acc, dx=.10, bevel=.015, top=.85)
    n.plus = dict(tun=(.20, .85, .06), arip=(.30, -1.02, .06), jet=(.40, -.55, -.03), creasta=(-.95, .24)); n.bot = (0, 2.0, -.04); n.sar = .8; return n


def berbecul():
    n = Nava("#c9ced8", "#8a5a34", "#6b3f22", auriu="#e0a04a", lumina="#8fe8ff", miez="#a8f0ff", metal=.6, rough=.3); r = n.roll
    body("f", [(-1.35, .34, .26, .0), (-1.0, .52, .36, .02), (-.3, .56, .40, .03), (.4, .48, .38, .03), (.95, .36, .30, .02), (1.25, .24, .2, .0), (1.38, .05, .05, 0)], n.corp, r, e=3.2)
    # coarnele: două arce groase care îmbrățișează botul
    for q in (-1, 1):
        P = []; R = []
        for k in range(15): a = math.radians(-18 + k * 15); P.append((.98 + .46 * math.cos(a) * .92, .92 + .56 * math.sin(a)))
        for k in range(14, -1, -1): a = math.radians(-18 + k * 15); u = k / 14; w = .30 * (1 - u) ** .7 + .03; R.append((.98 + (.46 - w) * math.cos(a) * .92, .92 + (.56 - w) * math.sin(a)))
        g = empty(f"corn{q}", r, (q * .5, .3, 0)); plate("corn", [(q * (x - .22) - q * .5, y - .3) for x, y in P + R], -.12, .22, n.ar, g, bevel=.05, top=.93); n.misca(g, (q * .12, .10, 0), (0, 0, -q * 14))
        for k in (2, 5, 8): a = math.radians(-18 + k * 15); plate("inel", [(q * (.76 + .30 * math.cos(a + d) * f) - q * .5, .92 + .36 * math.sin(a + d) * f - .3) for d, f in ((-.09, .55), (-.09, 1.55), (.09, 1.55), (.09, .55))], -.05, .245, n.aur, g, bevel=.012)
        plate("umar", [(q * .40, .55), (q * .92, .38), (q * 1.12, -.10), (q * 1.08, -.72), (q * .78, -1.02), (q * .42, -.95)], -.08, .20, n.corp, r, bevel=.06, top=.86); plate("umar2", [(q * .62, .25), (q * .94, .12), (q * .96, -.55), (q * .66, -.70)], .19, .25, n.acc, r, bevel=.02, top=.92); plate("l", [(q * 1.10, -.02), (q * 1.14, -.04), (q * 1.11, -.62), (q * 1.07, -.60)], .02, .16, n.lum, r, bevel=.004)
        n.tun(q * .80, .55, .16, L=.72, r=.085); n.motor(q * .62, -1.30, .22, lung=.6); n.varfuri.append((r, (q * 1.1, -.7, 0)))
    n.motor(0, -1.42, .20, lung=.55); n.cabina(.25, .92, .15, .34)
    body("miez", [(-1.0, .02, .02, .34), (-.88, .14, .08, .36), (-.4, .15, .10, .37), (-.05, .02, .02, .36)], n.miez, r, n=18, m=20); n.creasta([(.012, .06), (.16, .0), (.30, -.4), (.30, -.92), (.14, -1.12), (.012, -1.1)], .30, .50, n.acc, dx=.20, bevel=.035, top=.86); n.sim([(.07, -.2), (.12, -.24), (.18, -.75), (.07, -.8)], .49, .52, n.aur, bevel=.01)
    n.plus = dict(tun=(.24, 1.02, .16), arip=(1.0, -.85, .04), jet=(.32, -1.18, .05), creasta=(-.55, .52)); n.bot = (0, 1.38, 0); n.sar = 1.25; return n


def prisma():
    n = Nava("#e6e4f4", "#cfd0ea", "#6a55c8", auriu="#c9d4ff", lumina="#d59bff", miez="#f0c8ff", metal=.3, rough=.14); r = n.roll; cr = plain("cristal", "#9a86ff", .55, .05, 1); cr2 = plain("cristal2", "#58d8ff", .5, .05, 1)
    plate("baza", [(0, 1.55), (.22, .75), (.42, -.9), (.20, -1.25), (-.20, -1.25), (-.42, -.9), (-.22, .75)], -.10, .16, n.corp, r, bevel=.03, top=.62)
    plate("varf", [(0, 1.92), (.11, 1.15), (0, .72), (-.11, 1.15)], -.05, .16, cr2, r, bevel=.006, top=.18)
    # prisma centrală: fațete tăiate drept
    plate("prisma", [(0, .72), (.24, -.05), (.16, -.72), (0, -.95), (-.16, -.72), (-.24, -.05)], .14, .50, cr, r, bevel=.006, top=.30); body("miez", [(-.72, .01, .01, .1), (-.5, .09, .2, .12), (.1, .09, .2, .12), (.4, .01, .01, .1)], n.miez, r, n=14, m=16)
    for q, g, l in n.aripi([(.30, .55, -.55, .05, .04), (.32, .54, -.56, .05, .04), (.34, .53, -.57, .05, .04)], (.32, -.2), (.22, .16, .05), 12):
        for k, (a, b, c, d) in enumerate([((.34, .62), (.62, .18), (.62, -.62), (.34, -.50)), ((.66, .12), (.98, -.30), (.98, -.86), (.66, -.66)), ((1.02, -.36), (1.42, -.95), (1.30, -1.10), (1.02, -.90))]):
            plate("fat", [l(*a), l(*b), l(*c), l(*d)], -.03, .12 - k * .02, [n.ar, n.corp, cr][k], g, bevel=.012, top=.72); 
            if k < 2: plate("lumf", [l(b[0] + .005, b[1] - .03), l(b[0] + .035, b[1] - .07), l(c[0] + .035, c[1] + .02), l(c[0] + .005, c[1] + .03)], .0, .06, n.lum, g, bevel=.003)
        plate("ciob", [l(1.36, -.62), l(1.52, -.98), l(1.42, -1.42), l(1.32, -1.05)], -.02, .10, cr2, g, bevel=.004, top=.3); n.varfuri.append((g, (*l(1.5, -1.0), 0))); n.tun(q * .50, .34, .09, par=g, L=.5, r=.042); 
        t = n.T[-2:]; dx, dy = -q * .32, .2
        for o in t: o.location = (dx, dy, 0)
        for o in [c for c in g.children if c.name.startswith("carcasa")]: o.location = (o.location[0] + dx, o.location[1] + dy, o.location[2])
        n.tunuri[-1] = (g, (q * .50 + dx, .84 + dy, .09)); n.motor(q * .24, -1.35, .12, z=.02, lung=.42)
    n.cabina(.60, 1.12, .07, .17, rama=False); n.plus = dict(tun=(.16, 1.05, .05), arip=(.40, -.95, .10), jet=(.42, -1.05, .02), creasta=(-1.0, .22)); n.bot = (0, 1.92, 0); n.miezul = (0, -.2, .45); n.sar = .9; return n


def umbra():
    n = Nava("#23242e", "#1b1c26", "#3a2f66", inchis="#14151c", auriu="#5b4f8c", lumina="#a274ff", miez="#c39dff", metal=.55, rough=.42); r = n.roll
    body("f", [(-.75, .12, .08, .02), (-.35, .30, .17, .02), (.2, .26, .17, .02), (.8, .13, .10, .0), (1.3, .05, .04, -.02), (1.5, .008, .008, -.03)], n.corp, r, e=2.0)
    # aripă unică, cu bordul de fugă în zigzag
    for q, g, l in n.aripi([(.10, .86, -.62, .10, .02), (.45, .40, -.90, .075, .015), (.85, -.12, -.62, .05, .01), (1.25, -.62, -1.02, .035, -.01), (1.70, -1.28, -1.36, .012, -.03)], (.16, -.1), (.13, .05), 15, muchie=.10):
        plate("pl", [l(.30, .20), l(.62, -.12), l(.62, -.50), l(.30, -.42)], .06, .105, n.acc, g, bevel=.012, top=.92); plate("pl2", [l(.72, -.22), l(1.12, -.62), l(1.10, -.78), l(.72, -.52)], .04, .075, n.corp, g, bevel=.012, top=.92)
        plate("lin", [l(.34, .60), l(1.52, -1.10), l(1.50, -1.14), l(.34, .53)], .048, .066, n.lum, g, bevel=.003); plate("lin2", [l(.20, -.76), l(.45, -.93), l(.45, -.97), l(.20, -.80)], .02, .05, n.lum, g, bevel=.003); plate("lin3", [l(.88, -.66), l(1.24, -1.02), l(1.24, -1.06), l(.88, -.70)], .0, .03, n.lum, g, bevel=.003)
        n.varfuri.append((g, (*l(1.66, -1.3), 0))); f = plate("der", [l(.52, -.62), l(.56, -.60), l(.60, -1.18), l(.56, -1.24)], .05, .36, n.acc, g, bevel=.01, top=.75); f.rotation_euler = (0, math.radians(q * 24), 0)
    for q in (-1, 1): n.tun(q * .42, .18, .08, L=.42, r=.034, carcasa=False); n.motor(q * .20, -.98, .10, z=.03, lung=.5)
    n.cabina(.18, .86, .10, .15, rama=False); body("miez", [(-.55, .01, .01, .16), (-.45, .06, .05, .17), (-.1, .07, .05, .18), (.05, .01, .01, .17)], n.miez, r, n=14, m=16); n.creasta([(.01, .10), (.08, .04), (.13, -.4), (.01, -.62)], .16, .25, n.corp, dx=.11, bevel=.015, top=.85)
    n.plus = dict(tun=(.17, .62, .04), arip=(.34, -.85, .06), jet=(.40, -.72, .02), creasta=(-.62, .22)); n.bot = (0, 1.5, 0); n.miezul = (0, -.25, .25); n.sar = .8; return n


def roiul():
    n = Nava("#dfe9e6", "#1f8f80", "#0f5f58", auriu="#c7d8a0", lumina="#66ffb8", metal=.35, rough=.25); r = n.roll
    hx = lambda R, x=0, y=0, sy=1: [(x + R * math.cos(math.radians(60 * k)), y + sy * R * math.sin(math.radians(60 * k))) for k in range(6)]
    body("f", [(-1.25, .10, .10, .0), (-.9, .26, .22, .02), (-.2, .32, .28, .03), (.5, .24, .24, .02), (1.1, .12, .13, -.01), (1.55, .02, .02, -.03)], n.corp, r); plate("hex", hx(.60, 0, -.25, 1.05), -.10, .20, n.ar, r, bevel=.05, top=.84); plate("hex2", hx(.42, 0, -.25, 1.05), .19, .30, n.corp, r, bevel=.03, top=.88)
    for k in range(6): a = math.radians(60 * k + 30); plate("lh", [(math.cos(a + d) * R, -.25 + 1.05 * math.sin(a + d) * R) for d, R in ((-.30, .40), (-.30, .425), (.30, .425), (.30, .40))], .28, .315, n.lum, r, bevel=.003)
    ball("miez", .17, (0, -.25, .27), n.miez, r, (1, 1, .6), 24); n.creasta([(.01, .02), (.20, -.08), (.26, -.25), (.20, -.42), (.01, -.52)], .30, .42, n.acc, dx=.16, bevel=.02, top=.8)
    # cele două drone, andocate pe brațe
    for q in (-1, 1):
        plate("brat", [(q * .45, .02), (q * .98, -.05), (q * .98, -.20), (q * .45, -.30)], -.04, .06, n.inc, r, bevel=.02); g = empty(f"drona{q}", r, (q * 1.18, -.12, 0)); plate("d", hx(.30, 0, 0, 1.25), -.09, .13, n.corp, g, bevel=.035, top=.8); plate("d2", hx(.17, 0, 0, 1.25), .12, .19, n.ar, g, bevel=.02, top=.8); ball("ochi", .085, (0, .16, .15), n.lum, g, (1, 1, .6), 18)
        for s in (-1, 1): plate("ac", [(s * .14, .30), (s * .22, .22), (s * .20, .62), (s * .16, .66)], -.04, .06, n.acc, g, bevel=.012); plate("ad", [(s * .16, -.28), (s * .26, -.18), (s * .34, -.55), (s * .28, -.66)], -.04, .05, n.acc, g, bevel=.012)
        n.misca(g, (q * .20, .22, .02), (0, 0, -q * 10)); n.varfuri.append((g, (q * .3, 0, 0))); n.tun(q * .46, .20, .06, L=.55, r=.045); n.motor(q * .27, -1.18, .13, lung=.5)
        plate("coada", [(q * .30, -.72), (q * .56, -.92), (q * .62, -1.35), (q * .50, -1.38), (q * .32, -1.10)], -.03, .08, n.acc, r, bevel=.02, top=.88)
    n.cabina(.32, 1.0, .115, .22); n.plus = dict(tun=(.18, .85, .05), arip=(.58, -.80, .05), jet=(.50, -1.05, .02), creasta=(-.90, .22)); n.bot = (0, 1.55, 0); n.miezul = (0, -.25, .4); return n


def forja():
    n = Nava("#3b3f49", "#4a4038", "#8a2f12", inchis="#1c1e24", auriu="#c9863a", lumina="#ffae3d", miez="#ffc35c", metal=.8, rough=.36); r = n.roll
    body("f", [(-1.3, .30, .22, .0), (-.9, .46, .34, .02), (-.2, .48, .38, .03), (.45, .34, .30, .03), (.8, .30, .22, .02), (.95, .05, .05, 0)], n.corp, r, e=3.6)
    # un singur tun uriaș, cu două guri
    for q in (-1, 1): body("jgheab", [(-.2, .02, .02, .1), (-.1, .13, .13, .10), (.9, .12, .12, .08), (1.0, .02, .02, .08)], n.inc, r, n=16, m=22, e=3).location = (q * .15, .1, 0); n.tun(q * .15, 1.05, .09, L=.78, r=.095, carcasa=False)
    for k in range(4): plate("bara", [(-.33, .28 + k * .2), (.33, .28 + k * .2), (.33, .36 + k * .2), (-.33, .36 + k * .2)], -.06, .25 - k * .015, n.acc if k % 2 else n.inc, r, bevel=.02)
    for q, g, l in n.aripi([(.40, .30, -.75, .15, .02), (.75, .12, -.82, .13, .02), (1.15, -.18, -.86, .09, .01), (1.38, -.34, -.84, .04, .0)], (.42, -.25), (.16, .02), -9, muchie=.12):
        for k in range(4): plate("jar", [l(.56 + k * .17, -.10 - k * .06), l(.65 + k * .17, -.13 - k * .06), l(.65 + k * .17, -.62), l(.56 + k * .17, -.60)], .095 - k * .012, .135 - k * .012, n.lum, g, bevel=.006); plate("gril", [l(.51 + k * .17, -.02 - k * .06), l(.55 + k * .17, -.04 - k * .06), l(.55 + k * .17, -.70), l(.51 + k * .17, -.68)], .08, .175 - k * .015, n.inc, g, bevel=.008)
        plate("scut", [l(1.22, .02), l(1.42, -.08), l(1.48, -.70), l(1.40, -1.10), l(1.24, -.98)], -.08, .16, n.acc, g, bevel=.03, top=.85); n.varfuri.append((g, (*l(1.42, -.5), 0)))
    for q in (-1, 1): n.motor(q * .30, -1.45, .20, lung=.6); tube("cos", [(0, .10), (.30, .10), (.34, .125), (.40, .125), (.40, .085), (.30, .08)], n.inc, r, (q * .36, -.62, .24), axis="Z", m=24); tube("cosj", [(.30, .08), (.31, .01)], n.miez, r, (q * .36, -.62, .24), axis="Z", m=20)
    n.cabina(-.28, .28, .13, .38); body("miez", [(-1.12, .02, .02, .28), (-1.0, .13, .10, .30), (-.6, .15, .12, .32), (-.4, .02, .02, .32)], n.miez, r, n=14, m=18); n.creasta([(.012, -.34), (.18, -.40), (.22, -.95), (.012, -1.18)], .32, .46, n.acc, dx=.17, bevel=.03, top=.84)
    n.plus = dict(tun=(.42, .55, .10), arip=(.62, -1.02, .05), jet=(.58, -1.10, .0), creasta=(-.78, .48)); n.bot = (0, 1.83, 0); n.miezul = (0, -.75, .4); n.sar = 1.15; return n


def bastionul():
    n = Nava("#b4c0d2", "#7f98bb", "#3264b4", auriu="#e2b75c", lumina="#5cb8ff", miez="#9fdcff", metal=.65, rough=.24); r = n.roll
    body("f", [(-1.4, .22, .2, .0), (-1.0, .40, .32, .02), (-.2, .44, .36, .03), (.5, .36, .30, .02), (1.0, .20, .18, .0), (1.2, .03, .03, 0)], n.corp, r, e=2.8)
    # trei plăci de scut în evantai, în față
    for k, (a0, a1, R, w, z) in enumerate([(-24, 24, 1.52, .30, .06)]):
        P = [(R * math.sin(math.radians(a)), .10 + R * math.cos(math.radians(a))) for a in np.linspace(a0, a1, 14)] + [((R - w) * math.sin(math.radians(a)), .10 + (R - w) * math.cos(math.radians(a))) for a in np.linspace(a1, a0, 14)]; g = empty("sf", r); plate("scutf", P, -.10, .20, n.acc, g, bevel=.045, top=.95); n.misca(g, (0, .14, 0)); plate("m", [(R * .985 * math.sin(math.radians(a)), .10 + R * .985 * math.cos(math.radians(a))) for a in np.linspace(a0 + 3, a1 - 3, 14)] + [(R * .955 * math.sin(math.radians(a)), .10 + R * .955 * math.cos(math.radians(a))) for a in np.linspace(a1 - 3, a0 + 3, 14)], .16, .215, n.lum, g, bevel=.004)
    for q in (-1, 1):
        g = empty(f"sl{q}", r); arc = lambda R, a0, a1, nr=14: [(q * R * math.sin(math.radians(a)), .02 + R * math.cos(math.radians(a))) for a in np.linspace(a0, a1, nr)]
        plate("scutl", arc(1.55, 28, 82) + arc(1.17, 82, 28), -.12, .16, n.ar, g, bevel=.05, top=.95); plate("scutl2", arc(1.46, 34, 76) + arc(1.27, 76, 34), .15, .20, n.acc, g, bevel=.02, top=.97); plate("ml", arc(1.535, 31, 79) + arc(1.505, 79, 31), .10, .175, n.lum, g, bevel=.004); plate("scutj", arc(1.50, 88, 128) + arc(1.16, 128, 88), -.12, .12, n.ar, g, bevel=.05, top=.95); plate("aur", arc(1.42, 94, 122) + arc(1.24, 122, 94), .11, .15, n.aur, g, bevel=.015); n.misca(g, (q * .17, .05, 0), (0, 0, -q * 7))
        for y in (.55, -.25): plate("grinda", [(q * .28, y + .08), (q * 1.25, y + .05), (q * 1.25, y - .07), (q * .28, y - .12)], -.05, .05, n.inc, r, bevel=.02)
        n.tun(q * .62, .55, .10, L=.62, r=.062); n.motor(q * .32, -1.42, .19, lung=.6); n.varfuri.append((g, (q * 1.45, -.2, 0)))
    n.cabina(.15, .85, .14, .28); body("miez", [(-1.0, .02, .02, .30), (-.88, .13, .08, .33), (-.4, .14, .10, .34), (-.1, .02, .02, .33)], n.miez, r, n=16, m=18); n.creasta([(.012, .0), (.12, -.06), (.25, -.5), (.18, -1.0), (.012, -1.12)], .30, .47, n.acc, dx=.18, bevel=.03, top=.84)
    n.plus = dict(tun=(.26, .82, .10), arip=(.72, -1.05, .02), jet=(.60, -1.05, .0), creasta=(-.55, .49)); n.bot = (0, 1.62, 0); n.sar = 1.15; return n


def fulgerul():
    n = Nava("#eef3fb", "#d7e2f3", "#1e5bd6", auriu="#ffe27a", lumina="#7fd0ff", miez="#d8f0ff", metal=.3, rough=.2); r = n.roll
    body("f", [(-1.6, .06, .06, .0), (-1.2, .20, .17, .02), (-.4, .24, .24, .03), (.4, .19, .21, .02), (1.1, .10, .11, -.01), (1.7, .04, .04, -.03), (1.95, .008, .008, -.04)], n.corp, r)
    # aripi în formă de fulger, îndreptate înainte
    for q, g, l in n.aripi([(.16, .10, -.80, .06, .03), (.18, .10, -.80, .06, .03), (.2, .1, -.8, .06, .03)], (.20, -.3), (.14, .12, .04), 14):
        Z = [(.18, .02), (.66, -.46), (.60, -.08), (1.12, -.44), (1.04, .10), (1.62, .72), (1.34, -.42), (1.24, -.78), (.80, -.52), (.84, -.98), (.18, -.72)]; plate("z", [l(*p) for p in Z], -.04, .06, n.ar, g, bevel=.025, top=.95); plate("z2", [l(*p) for p in [(.30, -.20), (.70, -.62), (.68, -.28), (1.14, -.58), (1.12, -.22), (1.46, .36), (1.20, -.60), (.76, -.38), (.76, -.78), (.30, -.42)]], .055, .085, n.acc, g, bevel=.01); plate("zl", [l(*p) for p in [(.34, -.26), (.72, -.67), (.715, -.36), (1.15, -.64), (1.42, .22), (1.16, -.57), (.735, -.30), (.735, -.61), (.34, -.31)]], .08, .10, n.lum, g, bevel=.002); n.varfuri.append((g, (*l(1.6, .68), 0)))
    for q in (-1, 1):
        n.tun(q * .34, .22, .04, L=.72, r=.04); n.motor(q * .20, -1.45, .115, lung=.55); d = plate("der", [(q * .24, -.75), (q * .27, -.75), (q * .30, -1.62), (q * .26, -1.70)], .08, .46, n.acc, r, bevel=.01, top=.7); d.rotation_euler = (0, math.radians(q * 18), 0); plate("can", [(q * .10, 1.02), (q * .42, .72), (q * .46, .52), (q * .10, .72)], -.03, .02, n.acc, r, bevel=.01)
    n.cabina(.18, .92, .105, .20); body("miez", [(-1.0, .01, .01, .24), (-.9, .08, .07, .26), (-.3, .09, .08, .27), (0, .01, .01, .26)], n.miez, r, n=16, m=18); n.creasta([(.01, .06), (.07, .0), (.14, -.5), (.10, -1.0), (.01, -1.12)], .24, .38, n.acc, dx=.13, bevel=.02, top=.84)
    n.plus = dict(tun=(.17, .92, .05), arip=(.36, -1.12, .06), jet=(.40, -1.05, .0), creasta=(-.55, .40)); n.bot = (0, 1.95, 0); n.sar = .9; return n


def cometa():
    n = Nava("#d8f1f6", "#7cc7d8", "#17627c", auriu="#f0f6ff", lumina="#7dfff0", miez="#c8fffa", metal=.3, rough=.15); r = n.roll
    body("f", [(-1.0, .16, .14, .02), (-.5, .30, .26, .03), (.2, .44, .36, .04), (.8, .44, .34, .03), (1.25, .30, .24, .01), (1.5, .12, .10, .0), (1.56, .02, .02, 0)], n.corp, r, e=2.1); body("cap", [(.72, .30, .2, .12), (1.0, .37, .26, .06), (1.3, .27, .2, .02), (1.52, .10, .08, .0), (1.57, .01, .01, 0)], n.acc, r, e=2.0)
    # trei cozi care curg în spate
    for q, g, l in n.aripi([(.24, .55, -.30, .07, .03), (.55, .20, -.70, .055, .02), (.82, -.42, -1.25, .04, .0), (.98, -1.15, -1.72, .022, -.02), (1.02, -1.85, -1.95, .006, -.03)], (.28, .2), (.15, .02), 13, muchie=.16):
        plate("l", [l(.42, .28), l(.70, -.30), l(.92, -1.30), l(.89, -1.32), l(.66, -.34), l(.40, .22)], .06, .085, n.lum, g, bevel=.003); n.varfuri.append((g, (*l(1.0, -1.8), 0)))
    for q, g, l in n.aripi([(.10, -.30, -.85, .05, .06), (.24, -.60, -1.35, .04, .05), (.36, -1.25, -1.85, .02, .03), (.40, -1.95, -2.05, .006, .02)], (.12, -.5), (.08, -.02), 8, mat=n.corp, muchie=.2, nume="coada"): pass
    tube("inel", [(-.10, .43), (-.06, .50), (.10, .50), (.14, .43)], n.aur, r, (0, .12, .05), m=44); tube("inel2", [(-.02, .505), (.0, .515), (.05, .515), (.07, .505)], n.lum, r, (0, .12, .05), m=44)
    for q in (-1, 1): n.tun(q * .56, .55, .05, L=.60, r=.05)
    n.motor(0, -1.22, .21, z=.04, lung=.6); n.motoare.append(n.motoare[0]); n.cabina(.42, 1.12, .15, .30); body("miez", [(-.75, .01, .01, .22), (-.6, .10, .08, .25), (-.2, .13, .10, .30), (.0, .02, .02, .32)], n.miez, r, n=14, m=18); n.creasta([(.012, .02), (.14, -.04), (.19, -.4), (.012, -.86)], .27, .42, n.acc, dx=.15, bevel=.025, top=.82)
    n.plus = dict(tun=(.30, .98, .10), arip=(.48, -.75, .05), jet=(.36, -.78, .0), creasta=(-.45, .44)); n.bot = (0, 1.56, 0); n.miezul = (0, -.35, .35); return n


def eclipsa():
    n = Nava("#17181f", "#23242e", "#b98a35", inchis="#0d0e13", auriu="#ffcf6a", lumina="#ffd98a", miez="#fff0c4", metal=.75, rough=.22); r = n.roll
    arc = lambda R, a0, a1, y0=-.1, nr=26, sx=1.0: [(sx * R * math.sin(math.radians(a)), y0 + R * math.cos(math.radians(a))) for a in np.linspace(a0, a1, nr)]
    # discul negru cu coroană de lumină și semiluna care îl cuprinde
    tube("disc", [(-.06, .60), (.10, .62), (.18, .56), (.24, .40), (.27, .02)], n.corp, r, (0, -.1, 0), axis="Z", m=64); tube("cor", [(.02, .635), (.06, .66), (.10, .66), (.13, .635)], n.miez, r, (0, -.1, 0), axis="Z", m=64)
    for q in (-1, 1):
        g = empty(f"sem{q}", r); a = np.linspace(8, 168, 30); ex = [(q * 1.42 * math.sin(math.radians(v)), -.1 + 1.42 * math.cos(math.radians(v))) for v in a]; inn = [(q * (.80 + .10 * math.sin(math.radians(v))) * math.sin(math.radians(v)) + q * (.0), .10 + (1.12 if v < 90 else 1.02) * math.cos(math.radians(v))) for v in a[::-1]]; plate("sem", ex + inn, -.08, .13, n.ar, g, bevel=.035, top=.96)
        plate("aur", [(q * R * math.sin(math.radians(v)), -.1 + R * math.cos(math.radians(v))) for R, S in ((1.36, 1), (1.28, -1)) for v in (np.linspace(24, 150, 24) if S > 0 else np.linspace(150, 24, 24))], .12, .155, n.acc, g, bevel=.01); plate("lm", [(q * R * math.sin(math.radians(v)), -.1 + R * math.cos(math.radians(v))) for R, S in ((1.235, 1), (1.205, -1)) for v in (np.linspace(30, 142, 24) if S > 0 else np.linspace(142, 30, 24))], .12, .16, n.lum, g, bevel=.003)
        plate("colt", [(q * .10, 1.30), (q * .30, 1.24), (q * .16, 1.92), (q * .10, 1.98)], -.05, .10, n.acc, g, bevel=.02, top=.8); plate("coada", [(q * .20, -1.42), (q * .42, -1.32), (q * .52, -1.85), (q * .36, -1.95)], -.05, .08, n.acc, g, bevel=.02, top=.8); n.misca(g, (q * .20, .03, 0), (0, 0, q * 7)); n.varfuri.append((g, (q * 1.42, -.1, 0)))
        plate("spita", [(q * .50, .10), (q * 1.0, .16), (q * 1.0, -.02), (q * .50, -.12)], -.03, .07, n.inc, r, bevel=.02); n.tun(q * .62, .62, .10, par=g, L=.62, r=.05); n.motor(q * .22, -1.38, .15, lung=.6)
    body("bot", [(.25, .02, .02, .16), (.4, .15, .12, .14), (.8, .12, .11, .08), (1.2, .02, .02, .04)], n.corp, r, n=20, m=26); n.cabina(.42, 1.0, .08, .19, rama=False); body("miez", [(-.5, .02, .02, .22), (-.35, .17, .10, .24), (-.05, .19, .11, .25), (.16, .02, .02, .24)], n.miez, r, n=14, m=22); n.creasta([(.012, .26), (.20, .16), (.27, -.12), (.18, -.44), (.012, -.55)], .25, .37, n.corp, dx=.17, bevel=.03, top=.82)
    n.plus = dict(tun=(.17, .85, .08), arip=(.70, -.98, .04), jet=(.46, -1.05, .0), creasta=(-.10, .39)); n.bot = (0, 1.2, 0); n.miezul = (0, -.1, .35); n.sar = 1.05; return n


def coroana():
    n = Nava("#f4f1e8", "#efe6cf", "#c8912e", inchis="#3a3340", auriu="#ffd373", lumina="#8ff4ff", miez="#ffffff", metal=.45, rough=.17); r = n.roll; al = plain("safir", "#1a3fae", .5, .06, 1)
    body("f", [(-1.45, .16, .14, .0), (-1.0, .34, .28, .02), (-.2, .38, .33, .04), (.5, .28, .28, .03), (1.1, .15, .16, .0), (1.65, .05, .05, -.02), (1.98, .008, .01, -.03)], n.corp, r)
    # cinci vârfuri de coroană, tot mai mici spre margini; la ultimată se desfac în evantai
    for k, (x, y, L, rt) in enumerate([(.50, .30, 1.10, 6), (.92, -.02, .92, 13), (1.32, -.38, .74, 21)]):
        for q in (-1, 1):
            g = empty(f"v{k}{q}", r, (q * x, y - .5, 0)); plate("v", [(-.14, 0), (-.17, .30), (-.05, L * .78), (0, L), (.05, L * .78), (.17, .30), (.14, 0), (0, -.22)], -.05, .12 - k * .02, n.ar, g, bevel=.025, top=.80); plate("va", [(-.055, .05), (-.06, .30), (0, L * .72), (.06, .30), (.055, .05)], .09 - k * .02, .15 - k * .02, n.acc, g, bevel=.01, top=.85); ball("piatra", .062, (0, .18, .15 - k * .02), al, g, (1, 1.3, .7), 18); ball("vf", .045, (0, L * .97, .03), n.lum, g, (1, 1.4, .8), 14)
            g.rotation_euler = (0, 0, math.radians(-q * rt * .5)); n.mis.append((g, tuple(g.location), (q * (.07 + .07 * k), .07, .02), (0, 0, -q * rt * .9), 0)); n.mis[-1] += (math.degrees(g.rotation_euler[2]),)
            if k == 2: n.varfuri.append((g, (0, L, 0)))
    for q in (-1, 1):
        plate("banda", [(q * .26, -.30), (q * 1.46, -.80), (q * 1.50, -1.06), (q * .90, -1.00), (q * .28, -.92)], -.09, .07, n.ar, r, bevel=.035, top=.94); plate("banda2", [(q * .34, -.46), (q * 1.38, -.86), (q * 1.39, -.95), (q * .34, -.60)], .065, .10, n.acc, r, bevel=.01); plate("l", [(q * .36, -.70), (q * 1.28, -.965), (q * 1.28, -.99), (q * .36, -.74)], .065, .09, n.lum, r, bevel=.003)
        n.tun(q * .30, .62, .08, L=.70, r=.05); n.motor(q * .24, -1.45, .16, lung=.6); d = plate("der", [(q * .36, -.85), (q * .39, -.85), (q * .42, -1.6), (q * .38, -1.72)], .06, .46, n.acc, r, bevel=.01, top=.75); d.rotation_euler = (0, math.radians(q * 20), 0)
    n.cabina(.22, .98, .12, .27); body("miez", [(-1.0, .02, .02, .30), (-.88, .11, .09, .33), (-.4, .13, .11, .36), (-.05, .02, .02, .35)], n.miez, r, n=16, m=18); n.creasta([(.012, .04), (.09, -.02), (.21, -.45), (.14, -1.0), (.012, -1.12)], .30, .49, n.acc, dx=.18, bevel=.03, top=.84)
    n.plus = dict(tun=(.17, 1.05, .06), arip=(.62, -1.12, .04), jet=(.48, -1.18, .0), creasta=(-.52, .51)); n.bot = (0, 1.98, 0); return n


def voal(name, color, alfa=.5, rough=.12):
    """Material prin care se vede: `alfa` ajunge în imagine, deci lumea trece prin aripă."""
    n = N(name); p = n("ShaderNodeBsdfPrincipled", {"Base Color": lin(color), "Metallic": .35, "Roughness": rough, "Coat Weight": 1.0, "Coat Roughness": .05, "Emission Color": lin(color), "Emission Strength": .10}); t = n("ShaderNodeBsdfTransparent")
    fr = n.math("ADD", alfa, n.math("MULTIPLY", n("ShaderNodeLayerWeight", {"Blend": .35}).outputs["Facing"], 1 - alfa), clamp=True); m = n("ShaderNodeMixShader", {0: fr, 1: t.outputs[0], 2: p.outputs[0]}); n("ShaderNodeOutputMaterial", {0: m.outputs[0]}); n("ShaderNodeOutputAOV", {"Value": .62}, aov_name="Metal"); return n.m


def fantoma():
    """Trofeul de ametist: o manta de sticlă violetă, cu scheletul de lumină vizibil înăuntru și poale zdrențuite."""
    n = Nava("#d9d2f4", "#8f7be0", "#5b3fc0", inchis="#2a2350", auriu="#cdbdff", lumina="#c79bff", miez="#f0dcff", metal=.4, rough=.16); r = n.roll; v1 = voal("voal", "#9a7cff", .36); v2 = voal("voal2", "#b9a4ff", .34); v3 = voal("cap", "#cfc4ff", .60)
    body("oase", [(-1.15, .02, .02, .06), (-.9, .07, .07, .07), (-.2, .10, .09, .08), (.5, .09, .08, .07), (1.1, .05, .05, .03), (1.5, .01, .01, .0)], n.ar, r, n=26, m=20)
    body("gluga", [(-1.05, .05, .05, .02), (-.7, .25, .17, .03), (-.1, .36, .25, .05), (.45, .33, .25, .05), (.95, .20, .16, .02), (1.45, .07, .06, -.02), (1.78, .008, .008, -.04)], v3, r, e=2.1)
    for q, g, l in n.aripi([(.16, .74, -.58, .055, .03), (.52, .46, -.70, .045, .03), (.92, -.02, -.62, .032, .02), (1.30, -.62, -.98, .018, .0), (1.52, -1.12, -1.20, .006, -.02)], (.18, .05), (.13, .07), 15, mat=v1):
        # oasele aripii: o spiță pe bord și trei degete spre poale
        plate("bord", [l(.18, .76), l(.55, .50), l(.95, .02), l(1.34, -.60), l(1.55, -1.14), l(1.28, -.62), l(.90, -.06), l(.52, .40), l(.18, .66)], -.02, .085, n.ar, g, bevel=.012, top=.97)
        for k, (a, b) in enumerate((((.30, .52), (.44, -1.18)), ((.60, .30), (.80, -1.30)), ((.92, -.04), (1.14, -1.42)))): plate("os", [l(a[0] - .018, a[1]), l(a[0] + .024, a[1]), l(b[0] + .006, b[1]), l(b[0] - .006, b[1])], .03, .075, n.lum, g, bevel=.004)
        for k, (x0, x1, y0, yv) in enumerate(((.20, .56, -.54, -1.28), (.50, .92, -.58, -1.42), (.84, 1.26, -.54, -1.55), (1.16, 1.46, -.76, -1.50))): plate("poala", [l(x0, y0 + .10), l(x1, y0 - .02), l(x1 - .02, y0 - .40), l((x0 + x1) / 2 + .05, yv), l(x0 + .07, y0 - .42)], -.02 - .01 * k, .015 - .01 * k, v2, g, bevel=.006, top=.96)
        n.varfuri.append((g, (*l(1.52, -1.14), 0)))
    for q in (-1, 1): n.tun(q * .30, .58, .10, L=.46, r=.036, carcasa=False); n.motor(q * .15, -1.10, .085, z=.02, lung=.42); ball("ochi", .058, (q * .13, .98, .15), n.lum, r, (.75, 2.0, .6), 16)
    body("miez", [(-.52, .01, .01, .20), (-.4, .10, .08, .22), (-.1, .13, .10, .25), (.12, .01, .01, .24)], n.miez, r, n=14, m=18); n.creasta([(.012, .22), (.11, .12), (.19, -.20), (.10, -.66), (.012, -.84)], .24, .34, n.acc, dx=.15, bevel=.02, top=.82)
    for k in range(4): y = .52 - .30 * k; [plate("coasta", [(q * .05, y + .02), (q * (.24 - .02 * k), y - .07), (q * (.24 - .02 * k), y - .10), (q * .05, y - .03)], .15, .20, n.ar, r, bevel=.006) for q in (-1, 1)]
    n.plus = dict(tun=(.16, .92, .10), arip=(.34, -.90, .05), jet=(.34, -.92, .0), creasta=(-.36, .36)); n.bot = (0, 1.76, 0); n.miezul = (0, -.15, .32); n.sar = .85; return n


def infinitul():
    """Coroana Infinită: două bucle de aur alb care curg una în alta în jurul unui miez de stea."""
    n = Nava("#ffffff", "#fff8e6", "#e8a92e", inchis="#262238", auriu="#ffdc86", lumina="#9df6ff", miez="#ffffff", metal=.5, rough=.13); r = n.roll; ng = plain("noapte", "#0c0f26", .6, .08, 1)
    body("f", [(-1.35, .10, .10, .0), (-1.0, .24, .22, .02), (-.3, .29, .28, .05), (.4, .25, .26, .04), (1.05, .14, .15, .0), (1.6, .05, .05, -.02), (2.02, .008, .01, -.04)], n.corp, r)
    body("spate", [(-1.0, .02, .02, .22), (-.8, .12, .10, .24), (-.2, .15, .12, .28), (.24, .08, .06, .29), (.36, .01, .01, .27)], ng, r, n=20, m=22)
    # semnul infinitului trece pe sub fuselaj: o singură bandă, mai lată la margini, cu marginea interioară aprinsă
    lentila = voal("lentila", "#4fc8ff", .16); M = 61; T = np.linspace(-math.pi / 2, math.pi / 2, M); D = lambda t: 1 + math.sin(t) ** 2; B = lambda t: (1.50 * math.cos(t) / D(t), -.26 + 1.92 * math.sin(t) * math.cos(t) / D(t) - .10 * math.cos(t)); lat = lambda t: .10 + .10 * math.cos(t) ** 1.5; inalt = lambda t: .04 + .05 * math.sin(t)
    for q in (-1, 1):
        g = empty(f"bucla{q}", r, (q * .16, -.26, 0)); c = [B(t) for t in T]
        def norm(i): x0, y0 = c[max(0, i - 1)]; x1, y1 = c[min(M - 1, i + 1)]; tx, ty = x1 - x0, y1 - y0; L = math.hypot(tx, ty) or 1; return ty / L, -tx / L
        def banda(pr, mat, t0=0, t1=M - 1, smooth=True):
            """Secțiunea `pr` (de-a latul, înălțime) trasă de-a lungul buclei; +1 este marginea din afară."""
            v, f = [], []; K = len(pr)
            for i in range(t0, t1 + 1):
                nx, ny = norm(i); w = lat(T[i])
                for u, h in pr: v.append((q * (c[i][0] + nx * u * w - .16), c[i][1] + ny * u * w + .26, inalt(T[i]) + h))
            for i in range(t1 - t0):
                for j in range(K): k = (i * K + j, (i + 1) * K + j, (i + 1) * K + (j + 1) % K, i * K + (j + 1) % K); f.append(k if q > 0 else k[::-1])
            f += [tuple(range(K)), tuple(range((t1 - t0) * K, (t1 - t0 + 1) * K))]; add("banda", v, f, mat, g, smooth=smooth)
        cut = lambda u0, u1, z0, z1: [(u0, z0), (u0, z1), (u1, z1), (u1, z0)]
        banda([(-1, -.04), (-.9, .05), (-.3, .085), (.5, .085), (1, .03), (1, -.05), (.2, -.09), (-.7, -.08)], n.ar); banda(cut(-1.35, -.98, -.01, .05), n.lum); banda(cut(-.05, .62, .07, .108), n.acc, 5, 27, False); banda(cut(-.05, .62, .07, .108), n.acc, 33, 55, False); banda(cut(.16, .40, .10, .118), ng, 8, 25, False); banda(cut(.16, .40, .10, .118), ng, 35, 52, False)
        plate("lentila", [(q * (c[i][0] - norm(i)[0] * lat(T[i]) - .16), c[i][1] - norm(i)[1] * lat(T[i]) + .26) for i in range(6, M - 6, 2)], .0, .02, lentila, g, bevel=0)
        # secera din afară: aripa propriu-zisă, cu vârful tras înainte și altul înapoi
        E = [(1.40, .12), (1.62, .30), (1.70, .62), (1.62, 1.08), (1.88, .52), (1.94, .04), (1.84, -.52), (1.52, -1.12), (1.10, -1.52), (1.36, -1.02), (1.50, -.70), (1.42, -.56), (1.60, -.22)]; e2 = [(q * (x - .16), y + .26) for x, y in E]; plate("secera", e2, -.05, .09, n.corp, g, bevel=.03, top=.94); plate("sec2", [(q * (x - .16), y + .26) for x, y in ((1.74, .46), (1.81, .30), (1.86, .02), (1.78, -.48), (1.50, -1.0), (1.60, -.74), (1.72, -.42), (1.78, .0))], .08, .125, n.acc, g, bevel=.01); plate("secl", [(q * (x - .16), y + .26) for x, y in ((1.665, .98), (1.92, .50), (1.98, .04), (1.88, -.54), (1.86, -.54), (1.955, .04), (1.895, .48))], -.0, .05, n.lum, g, bevel=.003)
        n.misca(g, (q * .12, .06, .03), (0, -q * 7, q * 9)); n.varfuri.append((g, (q * 1.0, -1.2, 0)))
        n.tun(q * .30, .66, .08, L=.66, r=.048); n.motor(q * .19, -1.36, .14, lung=.55); d = plate("der", [(q * .26, -.70), (q * .29, -.70), (q * .33, -1.50), (q * .28, -1.62)], .06, .44, n.acc, r, bevel=.01, top=.75); d.rotation_euler = (0, math.radians(q * 20), 0)
    n.cabina(.42, 1.12, .11, .25); body("miez", [(-.62, .02, .02, .36), (-.5, .11, .08, .38), (-.2, .13, .10, .40), (.05, .02, .02, .39)], n.miez, r, n=16, m=20); n.creasta([(.012, .18), (.10, .10), (.20, -.25), (.13, -.75), (.012, -.92)], .34, .48, n.acc, dx=.18, bevel=.03, top=.84)
    n.plus = dict(tun=(.16, 1.08, .06), arip=(.56, -1.20, .04), jet=(.42, -1.10, .0), creasta=(-.50, .50)); n.bot = (0, 2.0, 0); n.miezul = (0, -.25, .42); n.sar = 1.05; return n


def plus(n):
    """Piesele adăugate la treptele 5, 10, 15 și 20: tunuri, aripioare, propulsoare, creasta aurită."""
    G = [[], [], [], []]; r = n.roll
    for q in (-1, 1):
        x, y, z = n.plus["tun"]; G[0] += [tube("pt", [(-.30, .035), (-.24, .055), (.02, .055), (.04, .036), (.40, .034), (.41, .046), (.50, .046), (.50, .018)], n.otel, r, (q * x, y, z), m=20), tube("pt2", [(-.16, .058), (-.14, .066), (-.06, .066), (-.04, .058)], n.lum, r, (q * x, y, z), m=20)]
        x, y, z = n.plus["arip"]; pw = plate("pa", [(q * x, y + .26), (q * (x + .42), y - .06), (q * (x + .52), y - .42), (q * (x + .40), y - .40), (q * x, y - .06)], z, z + .05, n.acc, r, bevel=.015, top=.93); pl = plate("pal", [(q * (x + .06), y + .13), (q * (x + .38), y - .11), (q * (x + .46), y - .35), (q * (x + .43), y - .35), (q * (x + .35), y - .13), (q * (x + .06), y + .09)], z + .045, z + .07, n.lum, r, bevel=.003); G[1] += [pw, pl]
        x, y, z = n.plus["jet"]; at = (q * x, 0, z); G[2] += [tube("pj", [(y + .42, .03), (y + .30, .075), (y - .10, .085), (y - .22, .07), (y - .22, .05), (y - .14, .045)], n.inc, r, at, m=22), tube("pji", [(y + .12, .088), (y + .10, .096), (y + .02, .096), (y, .088)], n.aur, r, at, m=22), tube("pjj", [(y - .15, .046), (y - .16, .01)], n.miez, r, at, m=18)]
        y, z = n.plus["creasta"]; G[3] += [plate("pc", [(q * .03, y + .34), (q * .10, y + .16), (q * .24, y - .02), (q * .30, y - .34), (q * .19, y - .18), (q * .07, y - .10), (q * .03, y - .30)], z, z + .05, n.aur, r, bevel=.012, top=.9)]
    y, z = n.plus["creasta"]; G[3] += [ball("pg", .075, (0, y + .10, z + .04), n.miez, r, (1, 1.6, .6), 18)]; return G


def pose(n, bank, op):
    n.root.rotation_euler = (math.radians(PITCH), 0, 0); n.roll.rotation_euler = (0, math.radians(MAX_BANK) * bank, 0); e = op * op * (3 - 2 * op)
    for m in n.mis: o, l, dl, dr, v = m[:5]; z0 = m[5] if len(m) > 5 else 0; o.location = tuple(l[k] + dl[k] * e for k in range(3)); o.rotation_euler = (math.radians(dr[0] * e), math.radians(dr[1] * e), math.radians(z0 + dr[2] * e))
    bpy.context.view_layer.update()


def ancore(n):
    at = lambda o, v: [round((o.matrix_world @ Vector(v)).x * PX, 2), round((o.matrix_world @ Vector(v)).y * PX, 2)]; mt = [at(*m) for m in n.motoare[:2]]
    if len(n.motoare) > 1 and n.motoare[0] == n.motoare[1]: mt = [at(n.motoare[0][0], [n.motoare[0][1][0] + d, *n.motoare[0][1][1:]]) for d in (-.05, .05)]
    return {"tun": [at(*t) for t in n.tunuri[:2]], "motor": mt, "varf": [at(*v) for v in n.varfuri[:2]], "bot": at(n.roll, n.bot), "miez": at(n.roll, n.miezul)}


def scanteia():
    """Prima navă este modelată în nava.py; de aici ia doar piesele treptelor (STRAT=plus)."""
    import nava; n = Nava("#b9c3d3", "#9fabc0", "#103a8c"); root, roll, P, T = nava.build(); bpy.data.objects.remove(n.roll); bpy.data.objects.remove(n.root); n.root, n.roll, n.T = root, roll, T; n.tunuri = [(roll, (0, 0, 0))] * 2; n.motoare = [(roll, (0, 0, 0))] * 2; n.varfuri = list(n.motoare)
    n.plus = dict(tun=(.24, .95, .06), arip=(.40, -1.28, .08), jet=(.47, -1.15, -.03), creasta=(-.62, .51)); return n


NAVE = [scanteia, viespea, berbecul, prisma, umbra, roiul, forja, bastionul, fulgerul, cometa, eclipsa, coroana, fantoma, infinitul]
if __name__ == "__main__":
    out, care = sys.argv[1], sys.argv[2]; sel = [tuple(map(int, q.split(","))) for q in sys.argv[3].split()] if len(sys.argv) > 3 else None; os.makedirs(out, exist_ok=True); fel = os.environ.get("STRAT", "corp tun plus").split()
    reset(); studio(.62); ran = bool(os.environ.get("RANITA")); n = {f.__name__: f for f in NAVE}[care](); G = plus(n); toate = sum(G, []); camera(W, H); tabel = {}; M = [x for x in bpy.data.objects if x.type == "MESH" and x not in toate and x not in n.T]
    def randeaza(nume): c, m = bake(shot()); np.savez_compressed(f"{out}/{nume}.npz", c=c, m=m)
    if os.environ.get("DRONA"):
        # drona Roiului, singură, în cinci înclinări: zboară pe lângă navă
        g = bpy.data.objects["drona1"]; F = [x for x in bpy.data.objects if x.type == "MESH" and x.parent == g]
        for x in bpy.data.objects:
            if x.type == "MESH": x.hide_render = x not in F
        for k in range(5): pose(n, 0, 0); g.location = (0, 0, 0); n.roll.rotation_euler = (0, math.radians(-26 + 13 * k), 0); g.scale = (1.25,) * 3; bpy.context.view_layer.update(); randeaza(f"drona.{k}")
        sys.exit()
    def arata(vaz, gol=()):
        for x in bpy.data.objects:
            if x.type == "MESH": x.hide_render = x not in vaz and x not in gol; x.is_holdout = x in gol
    for o in range(1 if ran else OPENS):
        for b in range(BANKS):
            if sel and (b, o) not in sel: continue
            pose(n, 2 * b / (BANKS - 1) - 1, o / (OPENS - 1)); tabel[f"{b},{o}"] = ancore(n)
            if ran: arata(M); randeaza(f"ranit_{b}_{o}"); continue
            if "corp" in fel: arata(M); randeaza(f"corp_{b}_{o}")
            if "tun" in fel: arata(n.T); randeaza(f"tun_{b}_{o}")
            if "plus" in fel and o == 0:
                for k in range(4): arata(sum(G[:k + 1], []), M); randeaza(f"plus_{k + 1}_{b}")
    if not ran: json.dump(tabel, open(f"{out}/ancore_{os.getpid()}.json", "w"))
