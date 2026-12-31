"""Orbita Albastră: suprafața planetei, norii, cerul și harta de mediu. Shaderul `fundal` le înfășoară pe o sferă care se rotește."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
from zgomot import *


def planeta(out):
    H, W = 2048, 1024
    a = fbm((H, W), (8, 4), 5, 7, .52); wx, wy = fbm((H, W), (10, 5), 71, 4), fbm((H, W), (10, 5), 93, 4)
    h = warp(a, wx * 130, wy * 130); h = h + .10 * fbm((H, W), (32, 16), 17, 5, .55, True) * step(-.02, .2, h); lev = np.quantile(h, .72); land = step(lev - .004, lev + .006, h)
    dep = np.clip((lev - h) / .42, 0, 1); sea = grad(dep ** .55, [(0, "#2fb3b8"), (.14, "#12779a"), (.34, "#0a4378"), (.7, "#06264f"), (1, "#041a3b")])
    e = np.clip((h - lev) / .40, 0, 1); dry = np.clip(.5 + 1.5 * fbm((H, W), (6, 3), 201, 4), 0, 1)
    ver = grad(e, [(0, "#4d6b3c"), (.2, "#35542f"), (.5, "#5b5a3c"), (.78, "#8d8069"), (1, "#eef2f5")]); des = grad(e, [(0, "#8f8060"), (.35, "#7d6746"), (.7, "#5f4a38"), (1, "#e4ddd2")]); ter = ver * (1 - dry[..., None]) + des * dry[..., None]
    k = gaussian_filter(h, 1.2, mode="wrap"); gx, gy = np.roll(k, -1, 1) - np.roll(k, 1, 1), np.roll(k, -1, 0) - np.roll(k, 1, 0); sh = np.clip(1 + (gx * -22 + gy * -22), .35, 1.7); ter *= sh[..., None]
    col = sea * (1 - land[..., None]) + ter * land[..., None]
    # nori: fronturi răsucite, cu miezuri dense și margini destrămate
    c = fbm((H, W), (12, 6), 330, 7, .56); c = warp(c, wx * 210 + 60 * fbm((H, W), (20, 10), 411, 3), wy * 170); m = step(-.10, .30, fbm((H, W), (4, 2), 520, 3) + .05); det = fbm((H, W), (48, 24), 611, 5, .6)
    mic = warp(fbm((H, W), (40, 20), 702, 6, .6), wx * 90, wy * 90)
    cl = step(-.04, .40, c * 1.15 + .34 * mic + .30 * (m - .42)); cl = np.clip(cl * (.72 + .55 * det) + .5 * step(.12, .5, mic) * step(.25, .75, m), 0, 1)
    # orașe pe coastă, pentru partea de noapte
    r = np.random.default_rng(9); pt = np.zeros((H, W), np.float32); coast = np.exp(-((h - lev - .03) / .05) ** 2) * land; pr = coast * step(.0, .35, fbm((H, W), (24, 12), 808, 4) + .05); pt[r.random((H, W)) < pr * .055] = 1
    orase = np.clip(gaussian_filter(pt, .7, mode="wrap") * 2.4 + gaussian_filter(pt, 3.5, mode="wrap") * 3.0, 0, 1)
    Image.fromarray(srgb8(col, 1)).save(f"{out}/planeta.png")
    Image.fromarray(np.dstack([(cl * 255), ((1 - land) * 255), (orase * 255)]).astype(np.uint8)).save(f"{out}/planeta_n.png")


def cer(out):
    """Spațiu adânc: praf interstelar cu volum și stele de mărimi și culori diferite."""
    H, W = 640, 512; a = fbm((H, W), (5, 4), 41, 6, .55); wx = fbm((H, W), (5, 4), 43, 4); d = warp(a, wx * 90, wx.T[:1].mean() + wx * 60); dens = step(-.15, .55, d); rid = step(.45, .95, warp(fbm((H, W), (5, 4), 57, 6, .55, True), wx * 80, wx * 40))
    col = grad(dens, [(0, "#010207"), (.4, "#040a1c"), (.75, "#10285c"), (1, "#2a57a8")]) * (.45 + 1.1 * rid[..., None]) + grad(step(.35, .7, fbm((H, W), (5, 4), 88, 5)), [(0, "#000000"), (1, "#23103c")]) * .5
    r = np.random.default_rng(3); st = np.zeros((H, W, 3), np.float32)
    for n, s, p in ((620, .48, .20), (110, .62, .55), (12, .95, 2.2)):
        l = np.zeros((H, W, 3), np.float32); y, x = r.integers(0, H, n), r.integers(0, W, n); t = r.random(n); l[y, x] = (np.stack([.6 + .5 * t, .75 + .15 * t, 1.1 - .35 * t], -1) * (r.random(n)[:, None] ** 2 * .8 + .2)); st += np.stack([gaussian_filter(l[..., k], s, mode="wrap") for k in range(3)], -1) * p * (2 * np.pi * s * s)
    Image.fromarray(srgb8(col * .9 + st * (1 - .6 * dens[..., None]), 2)).save(f"{out}/cer.png")


def mediu(out):
    """Harta de mediu: ce se oglindește în metal. Jos-dreapta planeta albastră, sus-stânga soarele, restul spațiu."""
    n = 128; y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1; y = -y; r2 = x * x + y * y
    def blob(cx, cy, sx, sy, a=0): c, s = np.cos(a), np.sin(a); u, v = (x - cx) * c + (y - cy) * s, -(x - cx) * s + (y - cy) * c; return np.exp(-(u / sx) ** 2 - (v / sy) ** 2)
    col = np.ones((n, n, 3)) * np.array([.010, .018, .045]); pl = step(-.15, .55, .75 * x - .65 * y + .10 * np.sin(5 * x + 2)); col += pl[..., None] * np.array([.10, .32, .66]) * (.75 + .5 * fbm((n, n), 4, 3, 4)[..., None])
    rim = np.exp(-((.75 * x - .65 * y - .16) / .07) ** 2); col += rim[..., None] * np.array([.35, .75, 1.0]) * .8
    col += blob(-.42, .52, .13, .34, .7)[..., None] * np.array([1.5, 1.45, 1.35]); col += blob(-.62, .02, .05, .5, .1)[..., None] * np.array([.35, .42, .55]); col += blob(.15, .72, .5, .07, -.15)[..., None] * np.array([.5, .6, .8])
    Image.fromarray(srgb8(gaussian_filter(col, (1.2, 1.2, 0)), 4)).save(f"{out}/mediu.png")


def centura_mediu(out):
    """Centura de Cristal în metal: fațete reci, violet și turcoaz, despărțite de muchii albe; soarele rămâne sus-stânga."""
    n = 128; y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1; y = -y; r = np.random.default_rng(12); P = r.uniform(-1.1, 1.1, (17, 2)); d = np.sqrt((x[..., None] - P[:, 0]) ** 2 + ((y[..., None] - P[:, 1]) * .62) ** 2); o = np.sort(d, -1); k = d.argmin(-1)
    pal = np.array([[.05, .06, .20], [.20, .12, .55], [.05, .34, .46], [.02, .03, .09], [.32, .22, .78], [.03, .12, .26]]); col = pal[k % 6] * (.35 + 1.1 * step(-1, 1, .5 * y - .3 * x + .5 * np.sin(k * 2.4)))[..., None]; col += (np.exp(-((o[..., 1] - o[..., 0]) / .028) ** 2) * step(-.9, .9, y + .4 * np.sin(k)))[..., None] * np.array([.50, .72, 1.0]) * .75
    def blob(cx, cy, sx, sy, a=0): c, s = np.cos(a), np.sin(a); u, v = (x - cx) * c + (y - cy) * s, -(x - cx) * s + (y - cy) * c; return np.exp(-(u / sx) ** 2 - (v / sy) ** 2)
    col += blob(-.42, .52, .13, .34, .7)[..., None] * np.array([1.5, 1.45, 1.4]) + blob(.55, -.35, .10, .5, -.5)[..., None] * np.array([.10, .75, .70]) * .8 + blob(.15, .72, .5, .07, -.15)[..., None] * np.array([.55, .5, .95])
    Image.fromarray(srgb8(gaussian_filter(col, (1.0, 1.0, 0)), 4)).save(f"{out}/centura_mediu.png")


def forja_mediu(out):
    """Forja Solară în metal: jos steaua aprinsă, sus fum întunecat, la mijloc o dungă de foc ca un orizont de topitorie."""
    n = 128; y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1; y = -y; w = fbm((n, n), 4, 63, 4); f = fbm((n, n), 6, 64, 5, .55, True); k = -y + .22 * w + .12 * np.sin(4 * x)
    col = np.ones((n, n, 3)) * np.array([.030, .014, .026]); jos = step(-.05, .75, k); col += jos[..., None] * np.array([1.0, .26, .05]) * (.30 + .85 * step(.1, .9, f))[..., None]; col += (step(.55, 1.05, k) * step(.3, .9, f))[..., None] * np.array([.9, .55, .16]); col += np.exp(-((k + .02) / .055) ** 2)[..., None] * np.array([1.0, .56, .24]) * .9
    def blob(cx, cy, sx, sy, a=0): c, s = np.cos(a), np.sin(a); u, v = (x - cx) * c + (y - cy) * s, -(x - cx) * s + (y - cy) * c; return np.exp(-(u / sx) ** 2 - (v / sy) ** 2)
    col += blob(-.42, .52, .12, .30, .7)[..., None] * np.array([1.4, 1.18, .95]) + blob(.62, .30, .05, .42, -.2)[..., None] * np.array([.55, .30, .60])
    Image.fromarray(srgb8(gaussian_filter(col, (1.0, 1.0, 0)), 4)).save(f"{out}/forja_mediu.png")


def nebula_mediu(out):
    """Nebuloasa Vie în metal: gaz violet cu fibre turcoaz, un șir de lumini vii pe margine; soarele rămâne sus-stânga."""
    n = 128; y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1; y = -y; w = fbm((n, n), 3, 83, 5); f = fbm((n, n), 4, 84, 5, .55, True); d = step(-.4, .5, w + .4 * x - .2 * y)
    col = np.ones((n, n, 3)) * np.array([.018, .012, .050]); col += d[..., None] * np.array([.34, .12, .78]) * (.35 + .8 * step(.2, .9, f))[..., None]; col += (step(.55, .97, f) * step(-.6, .6, .5 - y))[..., None] * np.array([.06, .80, .74]) * .9
    def blob(cx, cy, sx, sy, a=0): c, s = np.cos(a), np.sin(a); u, v = (x - cx) * c + (y - cy) * s, -(x - cx) * s + (y - cy) * c; return np.exp(-(u / sx) ** 2 - (v / sy) ** 2)
    for k in range(7): a = -2.5 + k * .34; col += blob(.72 * np.cos(a), .72 * np.sin(a), .055, .055)[..., None] * (np.array([.3, 1.2, 1.05]) if k % 2 else np.array([.9, .5, 1.3]))
    col += blob(-.42, .52, .12, .32, .7)[..., None] * np.array([1.25, 1.25, 1.45]) + blob(.15, .74, .5, .06, -.15)[..., None] * np.array([.42, .40, .95])
    Image.fromarray(srgb8(gaussian_filter(col, (1.0, 1.0, 0)), 4)).save(f"{out}/nebula_mediu.png")


def orizont_mediu(out):
    """Orizontul Negru în metal: întuneric aproape complet, un arc alb subțire al inelului și o margine rece; contrast maxim."""
    n = 128; y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1; y = -y; w = fbm((n, n), 4, 113, 4); col = np.ones((n, n, 3)) * np.array([.010, .012, .022]); col += step(-.2, .6, w)[..., None] * np.array([.05, .06, .11])
    r = np.hypot(x - .10, (y - .34) * 1.0); e = np.hypot(x - .10, (y - .34) / .24); col += np.exp(-((r - .30) / .030) ** 2)[..., None] * np.array([1.9, 1.85, 1.75]); col += (np.exp(-((e - .72) / .20) ** 2) * (1 - .45 * x))[..., None] * np.array([1.25, 1.12, .98]); col *= np.where(r < .27, .03, 1)[..., None]
    def blob(cx, cy, sx, sy, a=0): c, s = np.cos(a), np.sin(a); u, v = (x - cx) * c + (y - cy) * s, -(x - cx) * s + (y - cy) * c; return np.exp(-(u / sx) ** 2 - (v / sy) ** 2)
    col += blob(-.46, .56, .10, .30, .7)[..., None] * np.array([1.5, 1.55, 1.7]) + blob(.55, -.45, .42, .04, .5)[..., None] * np.array([.30, .42, .75])
    Image.fromarray(srgb8(gaussian_filter(col, (.9, .9, 0)), 4)).save(f"{out}/orizont_mediu.png")


def zgomot(out):
    n = 256; a = fbm((n, n), 4, 11, 6, .55); b = fbm((n, n), 4, 23, 5, .55, True); c = fbm((n, n), 16, 37, 4, .6); q = lambda v: (np.clip((v - np.quantile(v, .01)) / (np.quantile(v, .99) - np.quantile(v, .01)), 0, 1) * 255).astype(np.uint8)
    Image.fromarray(np.dstack([q(a), q(b), q(c)])).save(f"{out}/zgomot.png")


if __name__ == "__main__":
    o = sys.argv[1]; os.makedirs(o, exist_ok=True)
    for f in [globals()[n] for n in sys.argv[2:]] or (planeta, cer, mediu, centura_mediu, forja_mediu, nebula_mediu, orizont_mediu, zgomot): f(o)
