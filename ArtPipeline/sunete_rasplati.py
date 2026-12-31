"""Sunetele răsplăților din Endless. python3 sunete_rasplati.py <iesire>"""
from sintez import *
clop = lambda t, f, o, d: np.sin(2 * np.pi * f * t) * env(np.maximum(0, t - o), .0008, d) * (t >= o)
# Cristalizare: gheața se strânge, apoi se sparge în clinchete
t = T(.62); z = np.random.default_rng(5); x = mov(zg(len(t)), 7500, 2600, .05) * env(t, .001, .030) * 1.1 + sum(clop(t, f, o, d) * a for f, o, d, a in [(z.uniform(2100, 5600), .03 + .30 * z.random() ** 1.6, z.uniform(.018, .07), z.uniform(.18, .5)) for _ in range(16)]) + .5 * np.sin(sweep(t, 900, 420, .03)) * env(t, .0006, .03); scrie("cristalizare", sala(sat(x, 1.2), .5, .3), .75)
# Pip: două note care urcă, cu un fluierat vesel
t = T(.20); f = np.where(t < .07, 1568, 2093) * (1 + .035 * np.sin(2 * np.pi * 28 * t)); x = np.sin(2 * np.pi * np.cumsum(f) / R + .8 * np.sin(2 * np.pi * 784 * t)) * (env(t, .003, .028) * (t < .07) + env(np.maximum(0, t - .07), .003, .035) * (t >= .07)); scrie("pip", x, .6)
# Fantoma: aerul care trece prin ea, apoi un acord stins
t = T(.85); x = mov(zg(len(t)), 500, 5200, .16) * np.exp(-((t - .13) / .08) ** 2) * 1.3 + sum(np.sin(2 * np.pi * f * t + 1.1 * np.sin(2 * np.pi * f * 1.006 * t)) * env(np.maximum(0, t - .09), .03, .20) * (t > .09) * .4 for f in (466, 698, 932, 1397)); scrie("strabate", sala(sat(x, 1.2), .8, .4), .85)
# Coasa: un șuier care se învârte, cu tăiș metalic
t = T(.34); x = filt(zg(len(t)), 1400, 7000) * (.35 + .65 * np.sin(2 * np.pi * 13 * t + .4) ** 2) * env(t, .008, .11) + .45 * np.sin(sweep(t, 2700, 1250, .09)) * env(t, .002, .07) + .25 * np.sin(2 * np.pi * 3730 * t) * env(t, .001, .05); scrie("coasa", sat(x, 1.3), .75)
# Eclipsa Totală: lumina se stinge (coborâre lungă), apoi cununa vibrează
t = T(3.6); u = t / 3.6; jos = np.sin(sweep(t, 1500, 118, .42) + 1.8 * np.sin(sweep(t, 750, 59, .42))) * env(t, .004, .55); cor = sum(np.sin(2 * np.pi * f * (1 + .003 * np.sin(2 * np.pi * r * t)) * t) * a for f, r, a in ((233, 3.1, .6), (349, 2.3, .5), (466, 4.0, .35), (554, 1.7, .4), (932, 5.2, .18))) * (.75 + .25 * np.sin(2 * np.pi * 5.2 * t)); foc = filt(zg(len(t)), 700, 4200) * (.5 + .5 * np.sin(2 * np.pi * 10 * t)) * .45
at = bum(1.1, 3200, 110, .18, 1.4, .6); x = jos * .9 + (cor * .5 + foc) * np.clip((t - .18) / .5, 0, 1) * (1 - np.clip((u - .86) / .14, 0, 1)) * (.7 + .5 * u); x[:len(at)] += at * .7; scrie("eclipsa", sala(sat(x, 1.4), .6, .3), .92)
# glasurile celor două nave (ca în sunete.py: frecvență, coborâre, modulație, zgomot, coadă)
for n, (f, k, md, z, d) in dict(fantoma=(1245, 1.35, 3.2, .45, .055), infinitul=(784, 1.5, 1.2, .25, .075)).items():
    t = T(.05 + d * 2.6); ph = sweep(t, f, f * k, d); x = np.sin(ph + md * .4 * np.sin(ph * 1.51) * np.exp(-t / d)) + .4 * np.sin(ph * 2.01); scrie("voce_" + n, sat(x * env(t, .0008, d) + z * .5 * filt(zg(len(t)), max(700, f * .8), 6500) * env(t, .0005, d * .7), 1.5), .7)
# Stardust: clopoței risipiți, din ce în ce mai înalți
t = T(.60); z = np.random.default_rng(11); x = mov(zg(len(t)), 5200, 2200, .04) * env(t, .001, .022) * .8 + sum(clop(t, f, .015 + .055 * k, .05 + .012 * k) * (.62 - .06 * k) for k, f in enumerate((1568, 2093, 2637, 3136, 3951, 4699))); scrie("stelute", sala(sat(x, 1.1), .35, .25), .8)
# Bloom: un acord moale care se deschide
t = T(.55); u = np.clip(t / .16, 0, 1); x = sum(np.sin(2 * np.pi * f * t + (2.2 - 1.6 * u) * np.sin(2 * np.pi * f * 2 * t)) * env(t, .006 + .012 * k, .13) * a for k, (f, a) in enumerate(((523, .6), (784, .5), (1175, .4), (1568, .25)))) + mov(zg(len(t)), 900, 3200, .12) * env(t, .002, .05) * .7; scrie("floare", sala(sat(x, 1.1), .35, .3), .8)
# Ripple: picătura care cade și cele trei cercuri
t = T(.60); x = sum(np.sin(sweep(np.maximum(0, t - o), f, f * 1.9, .05)) * env(np.maximum(0, t - o), .001, .06) * (t >= o) * a for o, f, a in ((0, 620, 1.), (.095, 830, .55), (.19, 1040, .32))) + filt(zg(len(t)), 1800, 6000) * env(t, .0006, .012) * .5; scrie("undire", sala(sat(x, 1.1), .4, .25), .8)
