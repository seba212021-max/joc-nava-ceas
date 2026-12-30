"""Pufuri moi de fum, pentru avarii: densitate din zgomot fractal, umbrită din stânga sus. python3 fum.py <dosar fx>"""
import sys
import numpy as np
from scipy.ndimage import gaussian_filter, zoom
N = 64
for v in range(4):
    r = np.random.default_rng(40 + v); f = sum(zoom(r.normal(size=(k + 3, k + 3)), (N + 8) / (k + 3), order=3)[:N, :N] * .5 ** i for i, k in enumerate((3, 6, 12, 22))); y, x = np.mgrid[0:N, 0:N] / (N - 1) * 2 - 1
    d = np.clip(1.0 - np.hypot(x, y) * 1.12 + f * .24, 0, 1); a = np.clip(d * 1.5, 0, 1) ** 1.5; s = gaussian_filter(d, 1.5); l = np.clip(.56 + (np.roll(s, 2, 0) + np.roll(s, 2, 1) - 2 * s) * -4.2, .22, 1)
    a *= np.clip((1 - np.hypot(x, y)) * 6, 0, 1); np.savez_compressed(f'{sys.argv[1]}/fum.{v}.npz', c=(np.dstack([l * .80, l * .84, l * .92, a * .9]).clip(0, 1) * 255 + .5).astype(np.uint8))
