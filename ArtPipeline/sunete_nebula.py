"""Sunetele lumii 4, Nebuloasa Vie. python3 sunete_nebula.py <iesire>"""
from sintez import *
# un nor care se adună: o respirație umedă, cu două tonuri care alunecă în sus și bule mici
t = T(.95); u = t / .95; b = mov(zg(len(t)), 300, 1700, .45) * np.sin(np.pi * u ** .7) ** 1.5 * 1.5; c = sum(np.sin(2 * np.pi * np.cumsum(f * (1 + .22 * u) + 5 * np.sin(2 * np.pi * 5.2 * t)) / R) * a for f, a in ((220, .40), (329.6, .30), (440, .16))) * np.sin(np.pi * u) ** 1.2
p = np.zeros(len(t))
for k in range(7):
    i = int((.10 + .10 * k + .03 * rng.random()) * R); n = int(.05 * R); q = np.arange(n) / R; p[i:i + n] += np.sin(2 * np.pi * np.cumsum(620 + 90 * k + 6500 * q) / R) * np.sin(np.pi * q / .05) * .30
scrie("nor", sala(sat(b + c + p, 1.3), .4, .28), .8)
# un nor risipit: aerul fuge în lături, iar sclipirile lui cad ca niște clopoței
t = T(.62); b = mov(zg(len(t)), 3800, 500, .16) * env(t, .008, .14) * 1.6; c = np.zeros(len(t))
for k, f in enumerate((1318.5, 987.8, 1568, 784)): i = int(.045 * k * R); q = t[:len(t) - i]; c[i:] += (np.sin(2 * np.pi * f * q) + .35 * np.sin(2 * np.pi * f * 2.76 * q)) * env(q, .003, .11) * .28
scrie("risipit", sala(sat(b + c, 1.3), .45, .3), .75)
