"""Sunetele lumii 5, Orizontul Negru. python3 sunete_orizont.py <iesire>"""
from sintez import *
# mareea se anunță: un acord jos care se îndoaie în sus, ca o coardă trasă, și un oftat de aer care trece dintr-o parte
t = T(1.25); u = t / 1.25; c = sum(np.sin(2 * np.pi * np.cumsum(f * (1 + .06 * u ** 2)) / R + .5 * np.sin(2 * np.pi * f * .5 * t)) * a for f, a in ((92.5, .5), (138.6, .34), (185, .22), (277.2, .12))) * np.sin(np.pi * u ** .8) ** 1.2
b = mov(zg(len(t)), 260, 1500, .4) * np.sin(np.pi * u) ** 2 * .9
scrie("maree", sala(sat(c + b, 1.4), .5, .3), .8)
# clipa în care trage: o bătaie adâncă și un geamăt de metal care coboară
t = T(1.1); k = np.sin(2 * np.pi * np.cumsum(38 + 70 * np.exp(-t * 16)) / R) * env(t, .004, .30) * 1.2; g = sum(np.sin(2 * np.pi * np.cumsum(f * (1 - .10 * t) + 3 * np.sin(2 * np.pi * 3.1 * t)) / R) * a for f, a in ((196, .22), (291, .15), (437, .08))) * env(t, .05, .32)
scrie("maree_trage", sala(sat(k + g + mov(zg(len(t)), 900, 180, .25) * env(t, .02, .22) * .6, 1.6), .5, .28), .9)
# umbra care repetă focul: același foc, răsturnat și mai departe
t = T(.42); f = np.sin(2 * np.pi * np.cumsum(520 + 420 * np.exp(-((t - .16) / .05) ** 2)) / R) * np.exp(-((t - .17) / .06) ** 2) * .7 + np.sin(2 * np.pi * np.cumsum(780 - 900 * t) / R) * env(np.maximum(0, t - .18), .002, .07) * (t > .18) * .5
scrie("ecou_inamic", sala(sat(f, 1.4), .7, .4), .7)
