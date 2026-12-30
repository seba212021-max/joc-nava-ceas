"""Explozii volumetrice, proiectile, flăcări, halouri, cifre. Totul la mărimea exactă de pe ecran."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter, map_coordinates
from zgomot import *

G = "#"
def lin(h): return np.array([int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]) ** 2.2
def save(out, n, rgb, a=None):
    """Culoare liniară premultiplicată + alfa → imagine nepremultiplicată. Fără alfa: strat aditiv, alfa = cea mai puternică componentă."""
    rgb = np.clip(rgb, 0, 1) ** (1 / 2.2); a = rgb.max(-1) if a is None else np.clip(np.maximum(a, rgb.max(-1)), 0, 1); c = np.where(a[..., None] > 1e-3, rgb / np.maximum(a[..., None], 1e-3), 0)
    np.savez_compressed(f"{out}/{n}.npz", c=(np.dstack([np.clip(c, 0, 1), a]) * 255 + .5).astype(np.uint8))


VOL = None
DOAR = [int(q) for q in os.environ.get("CADRE", "").split()]
def volum():
    global VOL
    if VOL is None: VOL = (fbm((64, 64, 64), 4, 5, 4, .55), fbm((64, 64, 64), 4, 77, 4, .55, True))
    return VOL
def sample(v, p): return map_coordinates(v, [(p[k] * 64) % 64 for k in range(3)], order=1, mode="grid-wrap")


FOC = [(0, "#000000"), (.18, "#2a0502"), (.34, "#c9350a"), (.50, "#ff7a14"), (.74, "#ffd27a"), (1, "#ffffff")]
PLASMA = [(0, "#000000"), (.18, "#0b0530"), (.36, "#3a17b8"), (.54, "#5f7cff"), (.74, "#a8e4ff"), (1, "#ffffff")]
def explozie(n, N, seed, pal, fum, out, name, forta=1.0):
    """Minge de foc cu volum: se umflă repede, se răcește din exterior spre interior, iar fumul se destramă înainte de final."""
    a, b = volum(); D = n // 2; r = np.random.default_rng(seed); off = r.random(3); ax = (np.arange(n) + .5) / n * 2 - 1; az = (np.arange(D) + .5) / D * 2 - 1; Y, X, Z = np.meshgrid(-ax, ax, az, indexing="ij"); R0 = np.sqrt(X * X + Y * Y + Z * Z) + 1e-6; L = 2.0 / D
    # limbi de foc cu lungimi diferite: silueta nu este niciodată un cerc
    an = np.arange(8) * 2 * np.pi / 8 + r.uniform(-.34, .34, 8); dirs = np.stack([np.cos(an), np.sin(an), r.uniform(-.7, .7, 8)], 1); dirs /= np.linalg.norm(dirs, axis=1, keepdims=True); lung = r.permutation(np.linspace(.35, 1.0, 8)); cs = np.stack([(X * d[0] + Y * d[1] + Z * d[2]) / R0 for d in dirs]); lobe = np.max([l * np.clip((c - .62) / .38, 0, 1) ** 1.3 for l, c in zip(lung, cs)], 0)
    for f in (range(N) if not DOAR else DOAR):
        t = f / (N - 1); R = .20 + .58 * (1 - (1 - min(1, t * 1.12)) ** 3.2); k = .55 / (R + .25); flow = t * .22
        q = [X * k * .7 + off[0], Y * k * .7 + off[1] - flow, Z * k * .7 + off[2]]; w = sample(a, q)
        q2 = [X * k * 1.05 + w * .30 + off[1], Y * k * 1.05 - flow * 1.7 + w * .30, Z * k * 1.05 + w * .2 + off[0]]; m = sample(b, q2); q3 = [2.1 * c + m * .10 for c in q2]; fin = sample(b, q3)
        bul = .60 * m + .34 * fin                                     # bule: mari și mici
        er = step(.22, 1.06, t); ray = .56 * lobe * min(1, .4 + t * 3)
        rad = R * (.50 + ray) * (1 + .95 * w + .85 * bul); s = (rad - R0) / (.06 + .16 * t); dens = np.clip(s, 0, 1) * np.clip(1.15 + 1.5 * bul + .5 * w - er * 2.5, 0, 1.3); dens *= 1 - step(.80, .98, R0)
        # crăpăturile rămân fierbinți, crestele se răcesc primele
        T = np.clip((1.09 + .24 * forta - .80 * t ** 1.15) - .98 * bul - .37 * (R0 / R) ** 2 * (.45 + .55 * min(1, t * 3)) + .40 * w, 0, 1.0)
        E = grad(T, pal) * (dens * (T ** 1.6) * (13 if t < .08 else 9))[..., None]; sig = dens * ((7 if fum > .6 else 5 if fum > 0 else 2.6) + 1.5 * fum * step(.10, .45, t) - 3 * step(.5, .9, t))
        gy, gx, gz = np.gradient(gaussian_filter(dens, 1.1)); ln = np.sqrt(gx * gx + gy * gy + gz * gz) + 1e-4; lam = np.clip((gx * .55 + gy * .60 - gz * .55) / ln, 0, 1)
        glow = gaussian_filter((T ** 2) * dens, n * .05); S = ((lin("#8a8494") * (.05 + .30 * lam)[..., None]) * fum + grad(np.clip(.14 + glow * 1.5, 0, .62), pal) * .45) * (sig * .85)[..., None]
        tr = np.exp(-np.cumsum(sig[..., ::-1], -1) * L)[..., ::-1]; rgb = ((E + S) * tr[..., None]).sum(2) * L; al = 1 - np.exp(-sig.sum(-1) * L); rgb = 1 - np.exp(-rgb * 1.25); fade = 1 - step(.78, 1.0, t)
        save(out, f"{name}.{f}", rgb * fade, al * fade)


def radial(w, h=None): h = h or w; y, x = np.mgrid[0:h, 0:w]; return (x + .5) / w * 2 - 1, 1 - (y + .5) / h * 2
def marunte(out):
    def col(v, c): return v[..., None] * lin(c)
    x, y = radial(192); r = np.hypot(x, y); g = np.clip(np.exp(-(r / .34) ** 2) * .55 + np.exp(-(r / .13) ** 2) * .5 + .16 * np.clip(1 - r, 0, 1) ** 2, 0, 1) * (1 - step(.8, 1, r)); save(out, "halo", col(g, "#ffffff"))
    x, y = radial(64); r = np.hypot(x, y); g = np.clip(np.exp(-(r / .30) ** 2) * .75 + np.exp(-(r / .12) ** 2) * .5, 0, 1) * (1 - step(.75, 1, r)); save(out, "halo_mic", col(g, "#ffffff"))
    # scânteie: dâră subțire, cap luminos
    x, y = radial(12, 56); v = np.exp(-(x / (.10 + .16 * step(-1, 1, y))) ** 2) * step(-1, .7, y) * (1 - step(.80, 1, y)); save(out, "scanteie", col(np.clip(v * 1.2, 0, 1), "#ffffff"))
    x, y = radial(8, 96); v = np.exp(-(x / .30) ** 2) * (1 - np.abs(y)) ** 1.3; save(out, "praf", col(v * .8, "#bfe2ff"))
    # proiectilul navei: miez alb, plasmă cian; strat aditiv
    # tirul: vârf ascuțit și luminos, coadă care se subțiază până la zero
    x, y = radial(24, 76); u = np.clip((y + 1) / 2, 0, 1) if y[0, 0] > y[-1, 0] else np.clip((1 - y) / 2, 0, 1); lat = .30 * np.sqrt(np.clip((1 - u) / .16, 0, 1)) * np.clip(u / .84, 0, 1) ** .8 + 1e-3; ax = np.abs(x)
    core = np.exp(-(ax / lat) ** 2 * 1.1) * np.clip(u * 1.25, 0, 1) ** 1.6 * (1 - step(.93, 1, u)); glow = np.exp(-(ax / (lat * 1.5 + .16)) ** 2) * np.clip(u, 0, 1) ** 1.5 * (1 - step(.88, 1, u)) * (1 - step(.7, 1, ax)); save(out, "tir", col(core, "#ffffff") + col(glow, "#1fa6ff") * .95)
    # proiectilele inamice: nucleu alb, contur cald, margine întunecată ca să se vadă și peste lumină
    for n, s in (("glont", 26), ("glont_greu", 36)):
        x, y = radial(s); r = np.hypot(x, y); core = 1 - step(.26, .40, r); ring = (1 - step(.56, .68, r)) * (1 - core); dark = (1 - step(.74, .92, r)) * .60; hl = np.exp(-((x + .1) ** 2 + (y - .12) ** 2) / .05)
        rgb = col(core, "#ffffff") + ring[..., None] * grad(np.clip((r - .34) / .3, 0, 1), [(0, "#ffd34a"), (.45, "#ff7a1c"), (1, "#e02c0c")]); save(out, n, rgb, np.maximum(core + ring, dark))
    x, y = radial(72); r = np.hypot(x, y); save(out, "glont_halo", col(np.exp(-(r / .40) ** 2) * (1 - step(.7, 1, r)) * .75, "#ff6a1e"))
    # inel de undă, subțire, cu margine colorată
    x, y = radial(224); r = np.hypot(x, y); v = np.exp(-((r - .90) / .022) ** 2) + .34 * np.exp(-((r - .86) / .06) ** 2) * (r < .92); save(out, "unda", np.stack([v * .75, v * .9, v], -1) * (1 - step(.97, 1, r))[..., None])
    x, y = radial(96); r = np.hypot(x, y); v = np.exp(-((r - .86) / .045) ** 2) + .3 * np.exp(-((r - .78) / .12) ** 2) * (r < .9); save(out, "unda_mica", col(v * (1 - step(.95, 1, r)), "#ffffff"))
    # flash la gura tunului: 4 forme
    for k in range(4):
        x, y = radial(44, 60); q = fbm((60, 44), (4, 3), 900 + k, 4); yy = (y + 1) / 2; w = .30 * (1 - yy) ** .7 * (1 + q * .9) + .03; v = np.exp(-(x / np.maximum(w, .02)) ** 2) * step(0, .10, yy) * (1 - step(.45 + .3 * abs(q), .95, yy)); side = np.exp(-((y + .72) / .10) ** 2) * np.exp(-(np.abs(x) / .50) ** 2) * .7; v = np.clip(v + side, 0, 1.4); save(out, f"gura.{k}", (col(v ** 2.4, "#ffffff") + col(np.clip(v, 0, 1), "#2fb4ff") * .8) * (1 - step(.8, 1, np.abs(x)))[..., None])
    # flacăra motorului: 10 cadre care se repetă
    H, W, N = 88, 32, 10; no = fbm((N * 8, H * 2, W * 2), (2, 6, 3), 1234, 3)
    for k in range(N):
        x, y = radial(W, H); d = (1 - y) / 2; q = np.roll(no[k * 8], k * (H * 2) // N, 0)[:H, :W]; w = (.40 * (1 - d) ** .75 + .04) * (1 + q * .55 * d * 1.6); v = np.exp(-(x / np.maximum(w, .03)) ** 2) * (1 - step(.55 + q * .25, 1.0, d)) * step(0, .05, d); ring = .22 * np.cos(d * 26) * np.exp(-d * 3.2) + 1
        core = np.exp(-(x / np.maximum(w * .45, .02)) ** 2) * (1 - step(.25, .72 + q * .2, d)) * step(0, .05, d) * ring; save(out, f"flacara.{k}", col(np.clip(core, 0, 1.2), "#e6fbff") + col(np.clip(v, 0, 1), "#1c8dff") * .85); save(out, f"flacara_n.{k}", col(np.clip(core, 0, 1.2), "#ffffff") + col(np.clip(v, 0, 1), "#a8a8a8") * .85)
    x, y = radial(40, 40); save(out, "dara", col(np.exp(-(x / .34) ** 2) * (1 - step(.85, 1, np.abs(x))) * np.exp(-(y / .52) ** 2) * (1 - step(.8, 1, np.abs(y))), "#ffffff"))
    # rază subțire: anunțul lăncii și liniile de energie
    x, y = radial(16, 64); save(out, "linie", col(np.exp(-(x / .22) ** 2) * (1 - step(.8, 1, np.abs(x))), "#ffffff"))


def interfata(out):
    F = lambda s, w="SemiBold": ImageFont.truetype(f"/usr/share/fonts/opentype/inter/InterDisplay-{w}.otf", s * 4)
    def text(n, t, s, w="SemiBold", c="#ffffff"):
        f = F(s, w); b = f.getbbox(t); W, H = int(f.getlength(t)) // 4 + 6, int(s * 1.25); im = Image.new("L", (W * 4, H * 4)); ImageDraw.Draw(im).text((12, H * 2), t, font=f, fill=255, anchor="lm"); m = np.asarray(im.resize((W, H), Image.LANCZOS)) / 255.0; sh = gaussian_filter(m, 1.4) * .75; save(out, n, m[..., None] * lin(c), np.clip(m + sh * (1 - m), 0, 1))
    for k in "0123456789": text(f"c{k}", k, 24)
    text("c_x", "×", 24); text("c_p", "+", 24); text("c_v", ".", 24)
    def forma(n, W, H, fn, glow=None):
        im = Image.new("L", (W * 8, H * 8)); fn(ImageDraw.Draw(im), 8); m = np.asarray(im.resize((W, H), Image.LANCZOS)) / 255.0; return m
    # viața: siluetă mică de navă, plină sau goală
    P = [(11, 1), (14, 9), (20, 15), (20, 18), (14, 16), (11, 19), (8, 16), (2, 18), (2, 15), (8, 9)]
    for n, plin in (("viata", 1), ("viata_gol", 0)):
        m = forma(n, 22, 21, lambda d, k: d.polygon([(x * k, y * k) for x, y in P], fill=255)); e = np.clip(m - gaussian_filter(m, 1.0), 0, 1) * 2.2; y = np.linspace(0, 1, 21)[:, None]
        if plin: rgb = m[..., None] * grad(np.repeat(y, 22, 1), [(0, "#ffffff"), (1, "#7fd8ff")]); a = np.clip(m + gaussian_filter(m, 1.6) * .6, 0, 1)
        else: rgb = np.clip(e, 0, 1)[..., None] * lin("#8fb4d6") * .8; a = np.clip(m * .35 + e, 0, 1)
        save(out, n, rgb, a)
    m = forma("pauza", 20, 20, lambda d, k: [d.rounded_rectangle([x * k, 3 * k, (x + 4) * k, 17 * k], 1.6 * k, fill=255) for x in (4.5, 11.5)]); save(out, "pauza", m[..., None] * lin("#dcecff"), np.clip(m + gaussian_filter(m, 1.5) * .6, 0, 1))
    # bara bossului: sticlă întunecată și umplutură
    W, H = 236, 14; m = forma("b", W, H, lambda d, k: d.rounded_rectangle([1 * k, 2 * k, (W - 1) * k, (H - 2) * k], 5 * k, fill=255)); i = forma("b", W, H, lambda d, k: d.rounded_rectangle([2.2 * k, 3.2 * k, (W - 2.2) * k, (H - 3.2) * k], 4 * k, fill=255)); ed = np.clip(m - i, 0, 1); save(out, "bara", ed[..., None] * lin("#9fc4ea") * .75, np.clip(ed * .8 + i * .55, 0, 1))
    y = np.linspace(0, 1, 6)[:, None]; save(out, "bara_plin", np.repeat(grad(y, [(0, "#ffc2cf"), (.35, "#ff4a6c"), (1, "#a3102e")]), 8, 1), np.ones((6, 8)))
    m = forma("mon", 20, 20, lambda d, k: d.ellipse([2 * k, 2 * k, 18 * k, 18 * k], fill=255)); i = forma("mon", 20, 20, lambda d, k: d.ellipse([4.6 * k, 4.6 * k, 15.4 * k, 15.4 * k], fill=255)); y = np.repeat(np.linspace(0, 1, 20)[:, None], 20, 1); rgb = m[..., None] * grad(y, [(0, "#ffe9a8"), (.5, "#ffb52e"), (1, "#c46f0c")]) * (1 - .38 * i[..., None]); save(out, "ban", rgb, np.clip(m + gaussian_filter(m, 1.4) * .5, 0, 1))
    save(out, "alb", np.ones((8, 8, 3)), np.ones((8, 8)))


if __name__ == "__main__":
    o, w = sys.argv[1], sys.argv[2]; os.makedirs(o, exist_ok=True)
    if w == "marunte": marunte(o); interfata(o)
    if w == "mic": explozie(112, 28, 3, FOC, .45, o, "foc_a"); explozie(112, 28, 8, FOC, .45, o, "foc_b")
    if w == "mare": explozie(176, 36, 21, FOC, 1.0, o, "foc_mare", 1.12)
    if w == "plasma": explozie(176, 28, 33, PLASMA, 0, o, "plasma", 2.3)
