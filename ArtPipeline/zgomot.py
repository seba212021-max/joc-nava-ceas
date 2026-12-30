"""Zgomot periodic (se repetă fără cusătură) și ajutoare de culoare."""
import numpy as np


def perlin(shape, period, seed):
    """Zgomot Perlin periodic, 2D sau 3D, cu `period` celule pe fiecare axă."""
    r = np.random.default_rng(seed); d = len(shape); period = tuple(period) if hasattr(period, "__len__") else (period,) * d
    g = r.normal(size=period + (d,)).astype(np.float32); g /= np.linalg.norm(g, axis=-1, keepdims=True)
    ax = [np.arange(n, dtype=np.float32) / n * p for n, p in zip(shape, period)]; I = [a.astype(int) for a in ax]; F = [a - i for a, i in zip(ax, I)]
    out = np.zeros(shape, np.float32)
    for c in np.ndindex(*(2,) * d):
        idx = np.ix_(*[(I[k] + c[k]) % period[k] for k in range(d)]); G = g[idx]; w = np.ones(shape, np.float32); s = np.zeros(shape, np.float32)
        for k in range(d):
            f = F[k].reshape([-1 if j == k else 1 for j in range(d)]); q = f * f * f * (f * (f * 6 - 15) + 10); w = w * (q if c[k] else 1 - q); s = s + G[..., k] * (f - c[k])
        out += w * s
    return out


def fbm(shape, period, seed, oct=6, gain=0.5, ridge=False):
    period = tuple(period) if hasattr(period, "__len__") else (period,) * len(shape); o = np.zeros(shape, np.float32); a, t = 1.0, 0.0
    for k in range(oct):
        p = tuple(q * 2**k for q in period)
        if any(q * 2 > n for q, n in zip(p, shape)): break
        n = perlin(shape, p, seed + k * 31); o += a * ((1 - np.abs(n) * 2.6) if ridge else n * 1.6); t += a; a *= gain
    return o / t


def warp(img, dx, dy):
    from scipy.ndimage import map_coordinates
    h, w = img.shape; y, x = np.mgrid[0:h, 0:w].astype(np.float32); return map_coordinates(img, [y + dy, x + dx], order=1, mode="grid-wrap")


def step(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def grad(x, stops):
    """Trepte de culoare (poziție, #rrggbb) în sRGB, amestecate liniar."""
    p = [s[0] for s in stops]; c = np.array([[int(s[1][i:i + 2], 16) / 255 for i in (1, 3, 5)] for s in stops]) ** 2.2
    return np.stack([np.interp(x, p, c[:, k]) for k in range(3)], -1)


def srgb8(x, seed=0):
    """Liniar → sRGB pe 8 biți, cu granulație fină ca să nu apară benzi."""
    q = np.clip(x, 0, 1) ** (1 / 2.2) * 255; r = np.random.default_rng(seed); n = r.random(q.shape[:2]) - r.random(q.shape[:2]); return np.clip(q + (n[..., None] if q.ndim == 3 else n) * 0.9 + 0.5, 0, 255).astype(np.uint8)
