"""Proiectilele celor 8 arme și figurile ultimatelor. Albastru, verde-apă și violet sunt ale jucătorului; portocaliu și roz rămân ale pericolelor."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from efecte import *
from PIL import Image, ImageDraw


def col(v, c): return v[..., None] * lin(c)
def aa(W, H, fn, k=8):
    im = Image.new("L", (W * k, H * k)); fn(ImageDraw.Draw(im), k); return np.asarray(im.resize((W, H), Image.LANCZOS)) / 255.0


def evantai(out):
    # așchie de lumină: romb alungit, cu miez alb și margine verde-apă
    x, y = radial(22, 52); lat = np.where(y > .35, (1 - y) / .65, (1 + y) / 1.35) * .42 + 1e-3; ax = np.abs(x)
    core = np.exp(-(ax / (lat * .55)) ** 2) * (1 - step(.86, 1, np.abs(y))); glow = np.exp(-(ax / (lat + .14)) ** 2) * (1 - step(.7, 1, ax)) * (1 - step(.75, 1, np.abs(y))); save(out, "aschie", col(core, "#ffffff") + col(glow, "#12d8b0") * .95)


def racheta(out):
    # corp metalic cilindric, luminat din stânga sus; flacăra este separată
    W, H = 18, 38; x, y = radial(W, H); corp = aa(W, H, lambda d, k: d.polygon([(a * k, b * k) for a, b in [(9, 1), (12, 7), (12.6, 12), (12.6, 29), (5.4, 29), (5.4, 12), (6, 7)]], fill=255))
    arip = aa(W, H, lambda d, k: [d.polygon([(a * k, b * k) for a, b in P], fill=255) for P in ([(5.4, 21), (1, 30), (1, 34), (5.4, 31)], [(12.6, 21), (17, 30), (17, 34), (12.6, 31)], [(6.2, 29), (11.8, 29), (11, 33), (7, 33)])])
    u = np.clip(x / .42, -1, 1); nx = u; lum = np.clip(.20 + .95 * np.clip(-nx * .62 + .62 * np.sqrt(1 - np.clip(nx, -1, 1) ** 2), 0, 1) + .55 * np.exp(-((u + .45) / .18) ** 2), 0, 1.4)
    yy = (np.arange(H) + .5)[:, None] * np.ones((1, W)); baza = np.where((yy < 9)[..., None], lin("#38c6ff"), np.where(((yy > 13) & (yy < 15.5))[..., None], lin("#17324e"), lin("#dfe9f4"))); rgb = baza * lum[..., None] * corp[..., None]
    rgb += lin("#3d5876") * (.55 + .5 * (x < 0))[..., None] * (arip * (1 - corp))[..., None]; a = np.clip(corp + arip, 0, 1); save(out, "racheta", rgb, np.clip(a + gaussian_filter(a, .8) * .35, 0, 1))


def plasma(out, N=12):
    # sferă de plasmă vie: vine luminoase care curg în jurul unui miez alb
    n = 68; x, y = radial(n); r = np.hypot(x, y); z = np.sqrt(np.clip(1 - (r / .56) ** 2, 0, 1)); a = fbm((32, 32, 32), 4, 401, 4, .55, True); b = fbm((32, 32, 32), 4, 402, 4, .55)
    for k in range(N):
        t = 2 * np.pi * k / N; c, s = np.cos(t), np.sin(t); X, Z = x / .56 * c - z * s, x / .56 * s + z * c; P = [(X * .5 + .5) * 32, (y / .56 * .5 + .5) * 32, (Z * .5 + .5) * 32]; f = lambda v: map_coordinates(v, [q % 32 for q in P], order=1, mode="grid-wrap")
        vine = np.clip(1.15 * f(a) + .35 * f(b), 0, 1.2) * (r < .57); mar = np.exp(-((r - .52) / .055) ** 2) + .55 * np.exp(-((r - .46) / .10) ** 2) * (r < .5); corp = (1 - step(.50, .57, r)); miez = np.exp(-(r / .20) ** 2)
        halo = np.exp(-(r / .50) ** 2) * (1 - step(.72, 1, r)); rgb = col(np.clip(miez * 1.1 + vine ** 2.2 * .75 * corp + mar * .35, 0, 1.4), "#ffffff") + col(np.clip(mar + vine * corp * .8 + .22 * corp, 0, 1.3), "#18e07a") + col(halo * .8, "#0a8f6a"); save(out, f"plasma_g.{k}", rgb)


def bumerang(out):
    # lamă în semilună, cu tăiș luminos; se rotește în joc
    n = 64; x, y = radial(n); f = lambda d, k: (d.ellipse([8 * k, 8 * k, 56 * k, 56 * k], fill=255), d.ellipse([9.5 * k, 21 * k, 54.5 * k, 72 * k], fill=0)); m = aa(n, n, f); inte = gaussian_filter(m, 2.2); gy, gx = np.gradient(gaussian_filter(m, 1.6)); lam = np.clip(.42 + 3.2 * (gx * .6 + gy * .8), .08, 1.3)
    r = np.hypot(x, y); ta = m * np.exp(-((r - .71) / .045) ** 2); rgb = col(m * lam * (.45 + .55 * inte), "#b9cbe0") + col(ta, "#c8fbff") * 1.1 + col(gaussian_filter(ta, 2.4), "#1fb0ff") * 1.6; nit = np.exp(-(((x) ** 2 + (y - .54) ** 2) / .006)); rgb += col(nit * m, "#5fe0ff"); a = np.clip(m + gaussian_filter(m, 1.2) * .3, 0, 1); save(out, "bumerang", rgb, a)


def gravitatie(out, N=12):
    # miez negru înconjurat de un disc violet înclinat, care se rotește
    n = 60; x, y = radial(n); r = np.hypot(x, y); q = fbm((8, 64), 4, 511, 3)
    for k in range(N):
        an = (np.arctan2(y * 1.9, x) / (2 * np.pi)) % 1; e = np.hypot(x, y * 1.9); v = map_coordinates(q, [np.clip((e - .3) * 9, 0, 7), ((an + k / N) * 64) % 64], order=1, mode="grid-wrap"); disc = np.exp(-((e - .66) / .13) ** 2) * (.62 + .9 * v); fata = (y < 0) | (r > .34)
        negru = 1 - step(.30, .36, r); inel = np.exp(-((r - .37) / .035) ** 2); halo = np.exp(-(r / .52) ** 2) * (1 - step(.7, 1, r)) * .7; disc = np.clip(disc, 0, 1.3) * np.where(fata, 1, 0)
        rgb = col(halo * (1 - negru), "#5a2bff") + col(inel, "#d9ccff") + col(disc, "#a06bff") + col(np.clip(disc - .55, 0, 1), "#ffffff") * 1.1; save(out, f"gravit.{k}", rgb, np.clip(rgb.max(-1) ** .45 + negru * .92, 0, 1))


def fulger(out, N=6):
    # bucată de descărcare: capetele sunt mereu pe axă, deci se leagă între ele
    W, H = 40, 128
    for k in range(N):
        r = np.random.default_rng(70 + k); yy, xx = np.mgrid[0:H, 0:W].astype(float); p = np.zeros(H); pas = 64; amp = 10.0
        P = {0: 0.0, H: 0.0}
        while pas >= 4:
            for q in range(pas, H, 2 * pas): P[q] = (P[q - pas] + P[q + pas]) / 2 + r.uniform(-amp, amp)
            pas //= 2; amp *= .56
        K = sorted(P); p = np.interp(np.arange(H), K, [P[q] for q in K]); p = np.clip(p, -13, 13); pan = np.sqrt(1 + np.gradient(p) ** 2); d = np.abs(xx + .5 - W / 2 - p[:, None]) / pan[:, None]
        miez = np.exp(-(d / 1.25) ** 2); man = np.exp(-(d / 3.6) ** 2); hal = np.exp(-(d / 7.5) ** 2) * .30; mar = 1 - step(.72, 1, np.abs((xx + .5) / W * 2 - 1)); rgb = (col(miez, "#ffffff") + col(man, "#3c9dff") + col(hal, "#2a50ff")) * mar[..., None]
        save(out, f"fulger.{k}", rgb)


def meteor(out):
    # piatră cu fețe tăiate, încinsă la margini
    n = 40; x, y = radial(n); r = np.hypot(x, y); q = fbm((40, 40), 3, 611, 3); an = np.arctan2(y, x); R = .62 + .10 * np.cos(an * 3 + 1) + .07 * np.cos(an * 5) + .05 * q; m = 1 - step(R - .06, R + .02, r); h = gaussian_filter(np.sqrt(np.clip(1 - (r / .72) ** 2, 0, 1)) + .22 * fbm((40, 40), 6, 612, 3), .7); gy, gx = np.gradient(h); lam = np.clip(.35 + 6 * (gx * .5 + gy * .6), .05, 1.2)
    crap = np.clip(1 - np.abs(fbm((40, 40), 4, 613, 3)) * 7, 0, 1) ** 2; rgb = col(m * lam, "#6d7f9c") + col(m * crap * .9, "#8fdcff") + col(m * np.clip((r / R) ** 6, 0, 1) * .8, "#4aa8ff"); save(out, "meteor", rgb, np.clip(m + gaussian_filter(m, 1) * .3, 0, 1))


def holo(out, sursa):
    # navele de lumină, `<sursa>/<nava>/corp_<mijloc>_0.npz`: conturul și liniile navei adevărate, fără metal
    N = "scanteia viespea berbecul prisma umbra roiul forja bastionul fulgerul cometa eclipsa coroana fantoma infinitul".split()
    for k, n in enumerate(N):
        if not os.path.exists(f"{sursa}/{n}/corp_{10 if k == 0 else 7}_0.npz"): continue   # nava nu este randată acum: rămâne holograma veche
        c = np.load(f"{sursa}/{n}/corp_{10 if k == 0 else 7}_0.npz")["c"].astype(float) / 255; a = c[..., 3]; l = c[..., :3].mean(-1) * a; ed = np.clip(a - gaussian_filter(a, 1.4), 0, 1) * 2.4 + np.hypot(*np.gradient(gaussian_filter(l, .7))) * 2.2; H = a.shape[0]; lin_ = .75 + .25 * np.sin(np.arange(H) * np.pi / 2)[:, None]
        save(out, f"holo.{k}", col(np.clip((ed + l * .55 + a * .10) * lin_, 0, 1), "#ffffff"))


if __name__ == "__main__":
    o = sys.argv[1]; os.makedirs(o, exist_ok=True)
    for f in (evantai, racheta, plasma, bumerang, gravitatie, fulger, meteor): f(o)
    if len(sys.argv) > 2: holo(o, sys.argv[2])
