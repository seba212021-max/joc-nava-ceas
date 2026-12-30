"""Uneltele de sinteză folosite de efecte (sunete.py) și de muzica lumilor (muzica.py)."""
import sys, os, wave
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
R = 22050; out = sys.argv[1] if len(sys.argv) > 1 else "."; os.makedirs(out, exist_ok=True); rng = np.random.default_rng(7)

def T(d): return np.arange(int(d * R)) / R
def env(t, a, d, p=1.0): return np.clip(t / max(a, 1e-4), 0, 1) * np.exp(-np.maximum(0, t - a) / d) ** p
def sweep(t, f0, f1, k): f = f1 + (f0 - f1) * np.exp(-t / k); return 2 * np.pi * np.cumsum(f) / R
def zg(n): return rng.uniform(-1, 1, n)
def filt(x, lo=None, hi=None, o=2):
    if lo: x = sosfilt(butter(o, lo, "highpass", fs=R, output="sos"), x)
    if hi: x = sosfilt(butter(o, min(hi, R * .45), "lowpass", fs=R, output="sos"), x)
    return x
def mov(x, f0, f1, k, q=.25):
    """Zgomot trecut printr-un filtru care coboară: corpul exploziilor."""
    n = len(x); y = np.zeros(n); lp = bp = 0.0; t = np.arange(n) / R; f = 2 * np.sin(np.pi * np.minimum((f1 + (f0 - f1) * np.exp(-t / k)), R / 6.5) / R)
    for i in range(n): lp += f[i] * bp; hp = x[i] - lp - q * 2 * bp; bp += f[i] * hp; y[i] = lp
    return y
def sat(x, k=1.5): return np.tanh(x * k) / np.tanh(k)
def sala(x, d=.35, k=.16, coada=.5):
    n = int(d * R); ir = zg(n) * np.exp(-np.arange(n) / R / (d * .28)); ir = filt(ir, 300, 5200); ir /= np.sqrt((ir ** 2).sum()); y = np.concatenate([x, np.zeros(int(coada * n))]); return y + k * fftconvolve(y, ir)[:len(y)]
def scrie(n, x, v=.9, capat=.012):
    x = np.asarray(x, float); x = x - x.mean() * 0; m = np.abs(x).max(); x = x / m * v; k = int(capat * R); x[-k:] *= np.linspace(1, 0, k); a = int(.0008 * R); x[:a] *= np.linspace(0, 1, a)
    with wave.open(f"{out}/{n}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes())
def bum(d, f0, lo, k, corp=.8, troz=.3):
    t = T(d); a = mov(zg(len(t)), f0, lo, k) * env(t, .002, d * .24); b = np.sin(sweep(t, 230, 52, .06)) * env(t, .001, d * .20); c = filt(zg(len(t)), 1800) * env(t, .0005, .018) * .7
    r = filt(zg(len(t)) * (rng.random(len(t)) > .985), 900, 6000) * env(t, .03, d * .3) * 5 * troz; return sala(sat(a * 2.0 + b * corp + sat(b * 3) * .22 + c + r, 1.8), .4, .22)

