"""Sunetele lumii 3, Forja Solară. python3 sunete_forja.py <iesire>"""
from sintez import *
# anunțul: un vuiet care urcă, cu un ton din ce în ce mai încordat; se oprește exact când pornește focul
t = T(1.8); u = t / 1.8; pl = .55 + .45 * np.sin(2 * np.pi * np.cumsum(3 + 9 * u ** 1.6) / R)
scrie("dogoare", sat((filt(zg(len(t)), 380, 1900) * (.25 + .9 * u ** 1.5) + (np.sin(2 * np.pi * np.cumsum(196 + 190 * u ** 2) / R) * .55 + np.sin(2 * np.pi * np.cumsum(392 + 392 * u ** 2) / R) * .40 + np.sin(2 * np.pi * np.cumsum(588 + 610 * u ** 2) / R) * .20) * pl * (.35 + .65 * u)) * np.clip(t / .12, 0, 1), 1.4), .72)
# focul: o izbucnire care trece pe lângă tine și se stinge în scântei
t = T(1.35); a = mov(zg(len(t)), 5200, 420, .32) * env(t, .05, .42) * 2.2; b = filt(zg(len(t)), 420, 2600) * env(t, .10, .36) * (.75 + .25 * np.sin(2 * np.pi * 19 * t)); c = filt(zg(len(t)) * (rng.random(len(t)) > .992), 1200, 7000) * env(t, .15, .45) * 4
scrie("val_foc", sala(sat(a + b + c + np.sin(sweep(t, 330, 92, .16)) * env(t, .01, .25) * .8, 1.7), .5, .25), .95)
# jarul care se aprinde la loc
t = T(.34); scrie("aprins", sat(mov(zg(len(t)), 700, 4200, .10) * env(t, .05, .08) * 1.3 + np.sin(2 * np.pi * np.cumsum(420 + 1500 * (t / .34) ** 2) / R) * env(t, .06, .09) * .6, 1.4), .75)
