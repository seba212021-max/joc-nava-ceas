"""Iconița: nava randată la 1024 px peste planeta din joc. python3 iconita.py <nava.png> <iesire.png>"""
import sys, os
import numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import map_coordinates
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../Packages/Stelar/Sources/StelarJoc/Resources/Arta/'); N = 1024
def tex(n): return np.asarray(Image.open(A + n).convert('RGB')).astype(float) / 255
def ia(t, u, v): h, w, _ = t.shape; return np.stack([map_coordinates(t[..., k], [((1 - v) % 1) * h, (u % 1) * w], order=1, mode='wrap') for k in range(3)], -1)
P, M, C = tex('planeta.png'), tex('planeta_n.png'), tex('cer.png'); y, x = np.mgrid[0:N, 0:N]; x = x / N * 208; y = (1 - y / N) * 208
cx, cy, R = 168., 30., 150.; sx, sy = (x - cx) / R, (y - cy) / R; r = np.hypot(sx, sy); z = np.sqrt(np.clip(1 - r * r, 1e-4, 1)); so = np.array([-.62, .60, .50]); so /= np.linalg.norm(so)
u = np.arcsin(np.clip(sx, -.999, .999)) * R / 512 + .5; v = np.arcsin(np.clip(sy / np.sqrt(np.clip(1 - sx * sx, 4e-4, 1)), -.999, .999)) * R / 1024 + .12
l = sx * so[0] + sy * so[1] + z * so[2]; zi = np.clip(l * 1.7 + .16, 0, 1); zi = (zi * zi * (3 - 2 * zi))[..., None]; m = ia(M, u, v); nor = ia(M, u + .013, v + .3)[..., :1]
am = np.array([1, .5, .28]) + (np.array([1, .97, .93]) - np.array([1, .5, .28])) * np.clip(l * 3.2, 0, 1)[..., None]
c = ia(P, u, v) * zi * am; c = c * (1 - nor * .92) + nor * .92 * (am * .93 * zi + np.array([.012, .02, .045])); c += np.array([1, .66, .3]) * m[..., 2:] * (1 - zi) * .9
f = ((1 - z) ** 2)[..., None]; c = c + (np.array([.2, .5, 1]) * (.16 + .95 * zi) - c) * np.clip(f * 1.05, 0, .94)
af = np.maximum(0, r - 1)[..., None]; la = np.clip((sx * so[0] + sy * so[1]) / r * .6 + .62, .05, 1.2)[..., None]; cer = ia(C, x / 256 + .1, y / 256) * 1.2 + np.array([.16, .44, 1]) * (np.exp(-af * 26) * .9 + np.exp(-af * 7) * .25) * la + np.array([.02, .035, .08])
k = np.clip((1 - r) * R * 6 + .5, 0, 1)[..., None]; B = cer + (c - cer) * k
nava = Image.open(sys.argv[1]).convert('RGBA'); g = -18; q = np.asarray(nava).astype(float); al = q[..., 3:] / 255; q[..., :3] = np.clip((q[..., :3] / 255) ** .86 * 1.10, 0, 1) * 255; nava = Image.fromarray(q.astype(np.uint8)).resize((900, 900), Image.LANCZOS); F = Image.new('RGBA', (N, N)); F.paste(nava, (62, 40))
# flăcările: din cadrul de joc, mărite și estompate, sub navă
G = np.zeros((N, N, 3)); yy, xx = np.mgrid[0:N, 0:N].astype(float)
for mx in (452, 572):
    d = yy - 770; w = 30 * np.exp(-np.clip(d, 0, None) / 160) + 5; e = np.exp(-((xx - mx) / w) ** 2) * np.clip((d + 20) / 30, 0, 1) * np.exp(-np.clip(d, 0, None) / 95); G += e[..., None] * np.array([.55, .9, 1.15]) * 1.7; e2 = np.exp(-(((xx - mx) / 85) ** 2 + ((yy - 800) / 130) ** 2)); G += e2[..., None] * np.array([.05, .35, .8]) * .75
G = np.asarray(Image.fromarray((np.clip(G, 0, 2) * 127).astype(np.uint8)).rotate(g, Image.BICUBIC)).astype(float) / 127; F = F.rotate(g, Image.BICUBIC); s = np.asarray(F).astype(float) / 255; a = s[..., 3:]
um = np.asarray(F.getchannel('A').filter(ImageFilter.GaussianBlur(26))).astype(float)[..., None] / 255; B = B * (1 - .42 * um) + G; o = B * (1 - a) + s[..., :3] * a; Image.fromarray((np.clip(o, 0, 1) * 255).astype(np.uint8)).save(sys.argv[2])
