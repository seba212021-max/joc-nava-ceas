"""Toate sunetele și muzica jocului, sintetizate aici de la zero. python3 sunete.py <iesire>
Difuzorul ceasului nu redă bine sub 350 Hz: fiecare sunet grav primește și armonice medii, ca să se audă și acolo."""
import sys, os, wave
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
R = 22050; out = sys.argv[1]; os.makedirs(out, exist_ok=True); rng = np.random.default_rng(7)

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

# --- arme și lovituri
t = T(.11); scrie("tir", sat(np.sin(sweep(t, 2300, 520, .018)) * env(t, .0008, .026) + .45 * np.sign(np.sin(sweep(t, 1150, 260, .018))) * env(t, .0008, .018) + .5 * filt(zg(len(t)), 2500) * env(t, .0004, .007), 1.3), .8)
t = T(.20); scrie("foc_inamic", sat(np.sin(sweep(t, 900, 300, .05) + 2.2 * np.sin(sweep(t, 460, 170, .05))) * env(t, .003, .055), 1.4), .75)
t = T(.07); scrie("lovit", filt(zg(len(t)), 1700, 7000) * env(t, .0004, .010) + .6 * np.sin(sweep(t, 1900, 1200, .02)) * env(t, .0005, .016) + .3 * np.sin(2 * np.pi * 3170 * t) * env(t, .0005, .02), .7)
t = T(.16); scrie("scut_inamic", sum(np.sin(2 * np.pi * f * t) * env(t, .0006, d) * a for f, d, a in ((1240, .05, .6), (1873, .035, .5), (2790, .03, .35))) + .4 * filt(zg(len(t)), 2500) * env(t, .0004, .008), .7)
scrie("explozie_mica", bum(.42, 3800, 260, .05)); scrie("explozie_medie", bum(.62, 3300, 190, .08, 1.0, .5)); scrie("explozie_mare", bum(1.15, 3000, 130, .15, 1.2, .8)); a = bum(1.9, 3400, 110, .26, 1.3, 1.0); b = bum(1.2, 2600, 140, .2, 1.1, .8); a[int(.16 * R):int(.16 * R) + len(b)] += b[:len(a) - int(.16 * R)] * .7; scrie("explozie_boss", sat(a, 1.4))
t = T(.24); scrie("razant", filt(zg(len(t)), 1500, 6500) * np.exp(-((t - .06) / .035) ** 2) * .8 + np.sin(sweep(t, 1500, 2500, .05)) * np.exp(-((t - .07) / .04) ** 2) * .55 + np.sin(2 * np.pi * 3520 * t) * env(np.maximum(0, t - .07), .001, .04) * (t > .07) * .4, .75)
t = T(.6); scrie("scut", sala(sat(sum(np.sin(sweep(t, f * 1.35, f, .05) + 1.3 * np.sin(2 * np.pi * f * .5 * t)) * env(t, .001, d) * a for f, d, a in ((392, .16, .8), (587, .13, .6), (1174, .08, .4))) + mov(zg(len(t)), 5000, 500, .05) * env(t, .001, .07) * 1.2, 1.5), .5, .3))
x = bum(.6, 2500, 210, .06, 1.2, .9); scrie("lovitura", sat(x * .7 + filt(x, 500) * 1.8, 2.2))
t = T(.5); scrie("scut_gata", sala(sum(np.sin(2 * np.pi * f * t) * env(np.maximum(0, t - o), .012, .14) * (t > o) for f, o in ((784, 0), (1175, .07))), .4, .3), .6)
# --- armele
t = T(.13); scrie("evantai", sat(np.sin(sweep(t, 2900, 900, .02)) * env(t, .0008, .022) + .5 * np.sin(sweep(t, 3700, 1400, .015)) * env(t, .0008, .016) + .5 * filt(zg(len(t)), 3200) * env(t, .0004, .010), 1.3), .75)
t = T(.15); scrie("laser", sat(np.sin(2 * np.pi * 1180 * t + 1.7 * np.sin(2 * np.pi * 590 * t)) + .5 * np.sin(2 * np.pi * 2365 * t), 1.3) * np.sin(np.pi * t / .15) ** 2 * (.8 + .2 * np.sin(2 * np.pi * 47 * t)), .6)
t = T(.36); scrie("racheta", mov(zg(len(t)), 900, 4200, .12) * env(t, .02, .10) * 1.4 + .35 * np.sin(sweep(t, 420, 950, .12)) * env(t, .006, .08), .75)
t = T(.34); scrie("plasma_tir", sala(sat(np.sin(sweep(t, 980, 190, .06) + 2.4 * np.sin(sweep(t, 330, 70, .06))) * env(t, .002, .085) + .5 * mov(zg(len(t)), 3600, 400, .05) * env(t, .001, .05), 1.6), .3, .2), .85)
t = T(.17); scrie("arc", sat(filt(zg(len(t)) * (rng.random(len(t)) > .62), 1300, 8000) * env(t, .0004, .040) * 1.3 + .5 * np.sign(np.sin(2 * np.pi * 118 * t * (1 + .3 * np.sin(2 * np.pi * 61 * t)))) * filt(zg(len(t)), 700, 4000) * env(t, .001, .05), 1.8), .75)
t = T(.30); scrie("bumerang", filt(zg(len(t)), 900, 5200) * (.5 + .5 * np.sin(2 * np.pi * 21 * t - 1.2)) ** 2 * env(t, .015, .11) + .3 * np.sin(sweep(t, 1500, 700, .1)) * env(t, .002, .06), .75)
t = T(.40); scrie("gravit", sala(sat(np.sin(sweep(t, 210, 620, .16) + 2.6 * np.sin(sweep(t, 105, 310, .16))) * env(t, .012, .11), 1.6), .3, .25), .8)
t = T(.70); u = t / .7; scrie("vartej", sat(np.sin(sweep(t, 760, 150, .22) + 3 * np.sin(2 * np.pi * 37 * t)) * .8 + filt(zg(len(t)), 500, 3000) * (.5 + .5 * np.sin(2 * np.pi * (6 + 12 * u) * t)) * .7, 1.5) * np.clip(t / .02, 0, 1) * (1 - u) ** 1.4, .8)
scrie("pocnet", bum(.30, 4600, 420, .035, .6, .3), .85)
# --- ultimate
t = T(.24); u = t / .24; scrie("ult_aduna", (np.sin(2 * np.pi * np.cumsum(260 + 1500 * u ** 2.2) / R) * .6 + np.sin(2 * np.pi * np.cumsum(390 + 2260 * u ** 2.2) / R) * .35 + filt(zg(len(t)), 1800, 7000) * u * .55) * (.25 + .75 * u ** 1.4), .85, .006)
t = T(1.65); a = 0
for f in (110, 164.8, 220.6, 329.6, 441.5): a = a + ((t * f * (1 + .002 * np.sin(2 * np.pi * 5.3 * t)) + rng.random()) % 1 * 2 - 1) * (.9 if f < 300 else .55)
a = filt(a, 180, 3400) * (1 + .22 * np.sin(2 * np.pi * 31 * t)); n1 = filt(zg(len(t)), 700, 5200) * (.8 + .2 * np.sin(2 * np.pi * 17 * t)); at = bum(.7, 4200, 300, .07, 1.3, .2); x = sat(a * .5 + n1 * .5, 1.6) * np.clip(t / .015, 0, 1) * (1 - np.clip((t - 1.42) / .2, 0, 1)) * .72; x[:len(at)] += at[:len(x)] * .6; scrie("nova", sat(x, 1.3), .92)
t = T(.5); scrie("nova_stop", sala((np.sin(sweep(t, 1300, 180, .12)) * .6 + mov(zg(len(t)), 5000, 300, .1) * 1.3) * env(t, .004, .13), .5, .3), .7)
t = T(1.75); u = t / 1.75; scrie("gaura", sat((np.sin(sweep(t, 300, 92, .35) + 3 * np.sin(2 * np.pi * 46 * t)) * .7 + filt(zg(len(t)), 420, 2600) * 1.3 * (1 + .5 * np.sin(2 * np.pi * (3 + 7 * u) * t)) + np.sin(2 * np.pi * np.cumsum(220 + 700 * u ** 3) / R) * .7 * u + .35 * np.sin(2 * np.pi * 523 * t + 4 * np.sin(2 * np.pi * 6.1 * t))) * np.clip(t / .12, 0, 1) * (.55 + .45 * u) * (1 - np.clip((u - .97) / .03, 0, 1)), 1.5), .85)
a = bum(1.35, 5200, 150, .16, 1.4, .4); t = np.arange(len(a)) / R; scrie("implozie", sat(a + .35 * np.sin(sweep(t, 1900, 210, .11)) * env(t, .001, .2), 1.5), .95)
t = T(.55); scrie("ult_gata", sala(sum(np.sin(2 * np.pi * f * t) * env(np.maximum(0, t - o), .004, .13) * (t > o) + .25 * np.sin(4 * np.pi * f * t) * env(np.maximum(0, t - o), .004, .06) * (t > o) for f, o in ((659, 0), (988, .06), (1319, .12))), .5, .35), .75)
t = T(.16); scrie("nu", sat(np.sin(2 * np.pi * 233 * t) + .8 * np.sin(2 * np.pi * 466 * t) + .5 * np.sin(2 * np.pi * 247 * t * 2), 1.6) * env(t, .004, .045) * (1 - .8 * ((t > .055) & (t < .075))), .6)
t = T(.95); scrie("salva", sala(mov(zg(len(t)), 700, 3600, .25) * env(t, .05, .30) * 1.3 + sum(.5 * np.sin(sweep(np.maximum(0, t - o), 520, 1100, .1)) * env(np.maximum(0, t - o), .004, .05) * (t > o) for o in np.arange(8) * .09), .4, .25), .9)
t = T(.8); scrie("puls", sala(sat(np.sin(sweep(t, 1250, 105, .11) + 1.6 * np.sin(sweep(t, 420, 60, .11))) * env(t, .002, .20) + mov(zg(len(t)), 6000, 380, .09) * env(t, .001, .10), 1.7), .6, .35), .92)
t = T(1.5); u = t / 1.5; scrie("timp", sala(sum(np.sin(2 * np.pi * np.cumsum(f * (1 - .55 * u ** .7)) / R + .8 * np.sin(2 * np.pi * 3.1 * t)) * a for f, a in ((880, .5), (1318, .4), (1760, .3), (440, .5))) * env(t, .02, .5) + filt(zg(len(t)), 3500, 9000) * env(t, .01, .25) * .35, .9, .4), .85)
t = T(.8); scrie("dublura", sala(sum(np.sin(2 * np.pi * f * t + 1.5 * np.sin(2 * np.pi * f * 1.007 * t)) * env(np.maximum(0, t - o), .01, .16) * (t > o) for f, o in ((523, 0), (784, .05), (1047, .10), (1055, .16))), .6, .35), .8)
t = T(1.6); u = t / 1.6; scrie("meteori", sat(filt(zg(len(t)), 350, 2400) * (.3 + .7 * u) + np.sin(sweep(t, 1500, 380, .7)) * .45 + np.sin(sweep(t, 1130, 300, .7)) * .35, 1.5) * np.clip(t / .08, 0, 1) * (1 - np.clip((u - .8) / .2, 0, 1)), .7)
a = bum(1.3, 6500, 180, .12, 1.4, .5); t = np.arange(len(a)) / R; scrie("lancea", sat(a * .9 + (np.sin(sweep(t, 2600, 190, .16)) * .8 + .5 * np.sign(np.sin(sweep(t, 1300, 95, .16)))) * env(t, .001, .22), 1.8), .96)
a = bum(1.4, 3600, 220, .22, 1.2, 1.0); t = np.arange(len(a)) / R; scrie("fenix", sala(sat(a * .8 + sum(np.sin(2 * np.pi * f * t) * env(np.maximum(0, t - o), .02, .30) * (t > o) * .45 for f, o in ((392, .05), (587, .14), (784, .23), (1175, .32))), 1.4), .8, .3), .95)
a = bum(2.2, 6000, 95, .30, 1.6, 1.2); t = np.arange(len(a)) / R; scrie("supernova", sala(sat(a + .6 * np.sin(sweep(t, 2400, 70, .30)) * env(t, .001, .45), 1.7), .9, .35), .98)
# --- pradă și interfață
t = T(.26); scrie("moneda", sum(np.sin(2 * np.pi * f * t) * env(np.maximum(0, t - o), .0008, d) * (t >= o) * a for f, o, d, a in ((1318, 0, .03, .7), (1976, .035, .075, 1), (3951, .035, .04, .28), (5230, .035, .02, .15))), .7)
t = T(.6); scrie("bonus", sala(sum((np.sin(2 * np.pi * f * t) + .3 * np.sin(6 * np.pi * f * t)) * env(np.maximum(0, t - o), .003, .10) * (t > o) for f, o in ((523, 0), (784, .055), (1047, .11), (1568, .165))), .5, .3), .8)
t = T(.55); scrie("val", filt(zg(len(t)), 500, 3000) * np.exp(-((t - .2) / .11) ** 2) + .4 * np.sin(sweep(t, 330, 220, .2)) * np.exp(-((t - .2) / .12) ** 2), .6)
t = T(.07); scrie("clic", np.sin(sweep(t, 1500, 1050, .01)) * env(t, .0008, .014) + .3 * filt(zg(len(t)), 3000) * env(t, .0004, .003), .6)
t = T(.05); scrie("dinte", np.sin(sweep(t, 2100, 1700, .006)) * env(t, .0005, .007), .45)
t = T(.7); scrie("cumpara", sala(sum(np.sin(2 * np.pi * f * t) * env(np.maximum(0, t - o), .002, .16) * (t > o) for f, o in ((392, 0), (784, .05), (988, .10), (1568, .15))) + bum(.6, 3000, 300, .04, .6, 0)[:len(t)] * .5, .5, .3), .85)
# --- șeful
def sirena(d, f0, f1, k=1.0):
    t = T(d); f = f0 + (f1 - f0) * (.5 - .5 * np.cos(2 * np.pi * t / .72)); p = 2 * np.pi * np.cumsum(f) / R; return sat(np.sin(p + 1.6 * np.sin(p * .5)) + .5 * np.sin(2 * p), 2) * np.clip(t / .03, 0, 1) * (1 - np.clip((t - d + .25) / .25, 0, 1)) * k
x = sirena(1.44, 330, 495, .7); y = bum(1.5, 1800, 110, .3, 1.4, .3); n = max(len(x), len(y)); x = np.pad(x, (0, n - len(x))); x[:len(y)] += y * .9; scrie("boss_intra", sala(sat(x, 1.2), .6, .3), .95)
t = T(.62); u = t / .62; scrie("boss_incarca", sat(np.sin(2 * np.pi * np.cumsum(150 + 520 * u ** 2) / R + 2.2 * np.sin(2 * np.pi * np.cumsum(75 + 260 * u ** 2) / R)), 1.5) * (.2 + .8 * u) * (1 - np.clip((u - .95) / .05, 0, 1)), .75)
t = T(.8); p = (t * 9) % 1; scrie("boss_lance", sat(np.sin(2 * np.pi * 740 * t) + .6 * np.sin(2 * np.pi * 1110 * t), 1.4) * (p < .5) * np.clip(np.minimum(p, .5 - np.minimum(p, .5)) * 22, 0, 1) * (.35 + .65 * t / .8), .6)
t = T(.95); a = sum(((t * f + rng.random()) % 1 * 2 - 1) for f in (87, 131.5, 174, 262)); x = sat(filt(a, 150, 2400) * .5 * (1 + .3 * np.sin(2 * np.pi * 27 * t)) + filt(zg(len(t)), 500, 4200) * .55, 1.8) * np.clip(t / .006, 0, 1) * (1 - np.clip((t - .72) / .2, 0, 1)); scrie("boss_raza", x, .9)
a = bum(1.3, 2800, 130, .2, 1.3, .8); b = sirena(.9, 495, 660, .4); a[:len(b)] += b[:len(a)]; scrie("boss_faza", sat(a, 1.3), .95)
t = T(1.2); u = t / 1.2; scrie("boss_mort", sat(np.sin(sweep(t, 620, 70, .5) + 2 * np.sin(sweep(t, 310, 35, .5))) * .8 + filt(zg(len(t)), 400, 3000) * .3 * (.5 + .5 * np.sin(2 * np.pi * (24 - 14 * u) * t)), 1.6) * np.clip(t / .01, 0, 1) * (1 - u) ** .5, .85)
def alama(f, t, o, d): q = np.maximum(0, t - o); br = 1 + 2.2 * np.exp(-q / .12); return sum(np.sin(2 * np.pi * f * k * q) / k ** (1.0 + .35 * (2.6 - br)) for k in range(1, 7)) * env(q, .018, d) * (t > o)
t = T(1.9); scrie("victorie", sala(sat(sum(alama(f, t, o, d) for f, o, d in ((392, 0, .12), (523, .13, .12), (659, .26, .12), (784, .39, .55), (523, .39, .5), (330, .39, .5), (1047, .39, .4))) * .3, 1.2), .8, .35), .9)
t = T(1.7); scrie("infrangere", sala(sat(sum(alama(f, t, o, d) for f, o, d in ((392, 0, .2), (349, .22, .2), (311, .44, .25), (233, .7, .6), (294, .7, .5))) * .3, 1.2), .8, .35), .8)

# --- muzica: 132 bpm, 16 măsuri, patru straturi care se aprind după luptă (bază, tobe, temă, șef)
B = 60 / 132; N = int(round(64 * B * R)); mix = {k: np.zeros(N) for k in ("muzica_baza", "muzica_tobe", "muzica_tema", "muzica_sef")}
def pune(s, beat, x, v): i = int(beat * B * R); idx = (np.arange(len(x)) + i) % N; np.add.at(mix[s], idx, x * v)        # coada trece peste sfârșit, deci bucla nu are cusătură
def hz(m): return 440 * 2 ** ((m - 69) / 12)
AC = [(45, (57, 60, 64, 71)), (41, (57, 60, 65, 67)), (48, (55, 60, 64, 67)), (43, (55, 59, 62, 69)), (45, (57, 60, 64, 71)), (41, (53, 57, 60, 64)), (50, (57, 62, 65, 69)), (40, (56, 59, 62, 64))]
def saw(f, t, det=.004): return sum(((t * f * (1 + det * k) + .37 * k) % 1) * 2 - 1 for k in (-1, 0, 1)) / 3
for bar in range(16):
    r, ch = AC[(bar // 2) % 8]; b0 = bar * 4
    if bar % 2 == 0:
        t = T(8 * B + .5); e = np.clip(t / .5, 0, 1) * (1 - np.clip((t - 8 * B) / .5, 0, 1)); x = sum(saw(hz(m), t, .005) for m in ch) / 4; pune("muzica_baza", b0, filt(x, 220, 1500) * e * (.82 + .18 * np.sin(2 * np.pi * t / (4 * B))), .55)
    for k in range(8):
        m = r + (12 if k in (3, 6) else 0) + (7 if k == 7 else 0); t = T(.21); x = sat(filt(saw(hz(m), t, .003), None, 900) + .6 * np.sin(2 * np.pi * hz(m) * t) + .4 * sat(np.sin(2 * np.pi * hz(m) * 2 * t) * 3), 1.8) * env(t, .004, .085); pune("muzica_baza", b0 + k * .5, x, .42)
        pune("muzica_sef", b0 + k * .5, sat(filt(saw(hz(m - 0 if k % 2 == 0 else m + 1 if bar % 4 == 3 else m), t, .012), 200, 2600), 2.4) * env(t, .003, .07), .40)
    for k in range(16):
        n = ch[(k * 3 + bar) % 4] + 12 + (12 if k % 8 == 6 else 0); t = T(.22); x = (np.sin(2 * np.pi * hz(n) * t + 1.1 * np.sin(2 * np.pi * hz(n) * 2 * t) * np.exp(-t / .03))) * env(t, .002, .055); pune("muzica_baza", b0 + k * .25, x, .17 if k % 4 else .24)
    for k in range(4):
        t = T(.24); pune("muzica_tobe", b0 + k, sat(np.sin(sweep(t, 210, 50, .032)) * env(t, .001, .075) + .3 * filt(zg(len(t)), 1500) * env(t, .0004, .006), 2), .85)
        if k % 2: t = T(.26); pune("muzica_tobe", b0 + k, sat(filt(zg(len(t)), 900, 7000) * env(t, .001, .06) + .55 * np.sin(sweep(t, 330, 190, .02)) * env(t, .001, .045), 1.5), .55)
        for h in (0, .5, .75) if bar % 2 else (0, .5): t = T(.06); pune("muzica_tobe", b0 + k + h, filt(zg(len(t)), 5500) * env(t, .0005, .014 if h != .5 else .03), .22)
    if bar % 4 == 3:
        for k in range(6): t = T(.2); pune("muzica_tobe", b0 + 2.5 + k * .25, np.sin(sweep(t, 420 - 45 * k, 150 - 12 * k, .04)) * env(t, .001, .06), .35)
    if bar % 2 == 0:
        t = T(.5); pune("muzica_sef", b0, bum(.7, 1800, 120, .12, 1.2, .1), .5)
    for q in (0, 1.5, 3): t = T(.3); pune("muzica_sef", b0 + q, sat(sum(np.sin(2 * np.pi * hz(m + 12) * t + 2 * np.sin(2 * np.pi * hz(m + 12) * t)) for m in (ch[0], ch[0] + 1 if bar % 8 == 7 else ch[1], ch[2])) / 3, 1.6) * env(t, .006, .07), .32)
TEMA = [(0, 76, 1.5), (1.5, 74, .5), (2, 72, 1), (3, 71, 1), (4, 69, 2.5), (6.5, 72, .5), (7, 74, 1), (8, 76, 1.5), (9.5, 77, .5), (10, 76, 1), (11, 74, 1), (12, 72, 3), (15, 71, 1), (16, 72, 1.5), (17.5, 74, .5), (18, 76, 1), (19, 79, 1), (20, 76, 3), (23, 74, 1), (24, 74, 1.5), (25.5, 76, .5), (26, 74, 1), (27, 71, 1), (28, 67, 3), (31, 71, 1)]
for rep in range(2):
    for b, m, d in TEMA:
        m += 5 if False else 0; t = T(d * B + .18); f = hz(m + (12 if rep and b in (20, 28) else 0)); vib = 1 + .004 * np.sin(2 * np.pi * 5.2 * t) * np.clip((t - .18) / .2, 0, 1); ph = 2 * np.pi * np.cumsum(f * vib) / R; x = (np.sin(ph) + .42 * np.sin(2 * ph) + .22 * np.sin(3 * ph) + .10 * np.sin(5 * ph)) * np.clip(t / .015, 0, 1) * np.exp(-t / (d * B * 1.6)) * (1 - np.clip((t - d * B) / .18, 0, 1)); pune("muzica_tema", rep * 32 + b, x, .4)
        for e, v in ((.75, .30), (1.5, .16)): pune("muzica_tema", rep * 32 + b + e, filt(x, 500), .4 * v)
m0 = max(np.abs(sum(mix.values())).max(), 1e-6)
for k, x in mix.items():
    x = sat(x / m0 * 1.35, 1.2) * .8
    with wave.open(f"{out}/{k}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes())
# --- glasul fiecărei nave: un al doilea sunet, scurt, peste cel al armei (frecvență, coborâre, modulație, zgomot, coadă)
for n, (f, k, md, z, d) in dict(scanteia=(1450, .45, 0, .2, .030), viespea=(2500, .8, 6, .15, .018), berbecul=(520, .5, 1.5, .9, .060), prisma=(2093, .98, .8, 0, .070), umbra=(900, 1.7, .5, .35, .035), roiul=(1760, .7, 9, .1, .022), forja=(420, .6, 2.6, 1.2, .070), bastionul=(700, .9, 3.2, .4, .055), fulgerul=(3100, .3, 12, .6, .020), cometa=(1200, .35, .3, .7, .045), eclipsa=(620, 1.4, 4, .1, .060), coroana=(1568, .995, 1.2, .1, .085)).items():
    t = T(.05 + d * 2.6); ph = sweep(t, f, f * k, d); x = np.sin(ph + md * .4 * np.sin(ph * 1.51) * np.exp(-t / d)) + .4 * np.sin(ph * 2.01); scrie("voce_" + n, sat(x * env(t, .0008, d) + z * .5 * filt(zg(len(t)), max(700, f * .8), 6500) * env(t, .0005, d * .7), 1.5), .7)
# --- trofeul: fanfară scurtă de alamă, peste o explozie de lumină
t = T(1.5); x = sum(alama(f, t, o, d) * a for f, o, d, a in ((392, 0, .22, .8), (523, .11, .22, .8), (659, .22, .3, .9), (784, .33, .75, 1), (1047, .33, .7, .7), (1568, .33, .5, .25))); b = bum(1.2, 5200, 700, .10, .7, .3); x[:len(b)] += b * .35; scrie("trofeu", sala(sat(x, 1.2), .8, .34), .9)
