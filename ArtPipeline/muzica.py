"""Muzica lumilor 2–5: câte patru straturi (bază, tobe, temă, șef) care se aprind după luptă. python3 muzica.py <iesire> [lume]
Fiecare lume are tempoul, armonia, tobele și instrumentele ei; bucla nu are cusătură, fiindcă fiecare coadă trece peste sfârșit."""
from sintez import *

def hz(m): return 440 * 2 ** ((m - 69) / 12)
def saw(f, t, det=.004): return sum(((t * f * (1 + det * k) + .37 * k) % 1) * 2 - 1 for k in (-1, 0, 1)) / 3
def clopot(f, t, d, ra=3.5, ad=2.2): return (np.sin(2 * np.pi * f * t + ad * np.sin(2 * np.pi * f * ra * t) * np.exp(-t / (d * .22))) + .35 * np.sin(2 * np.pi * f * 2.003 * t) * np.exp(-t / (d * .4))) * env(t, .0015, d)
def toba(t, sus=210, jos=50, k=.032, d=.075): return sat(np.sin(sweep(t, sus, jos, k)) * env(t, .001, d) + .3 * filt(zg(len(t)), 1500) * env(t, .0004, .006), 2)

class Piesa:
    def __init__(s, cod, bpm, masuri=16): s.cod, s.B, s.N = cod, 60 / bpm, int(round(masuri * 4 * 60 / bpm * R)); s.m = {k: np.zeros(s.N) for k in ("baza", "tobe", "tema", "sef")}
    def pune(s, k, bataie, x, v): i = int(bataie * s.B * R); np.add.at(s.m[k], (np.arange(len(x)) + i) % s.N, x * v)
    def gata(s, tare=1.35):
        m0 = max(np.abs(sum(s.m.values())).max(), 1e-6)
        for k, x in s.m.items():
            x = sat(x / m0 * tare, 1.2) * .8
            with wave.open(f"{sys.argv[1]}/{s.cod}_{k}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes())

def centura():
    """Centura de Cristal: re minor, 124 bpm. Clopote de sticlă cu ecou, tobe rare și late, o temă limpede."""
    p = Piesa("centura", 124); B = p.B; AC = [(38, (62, 65, 69, 76)), (41, (60, 65, 69, 72)), (36, (60, 64, 67, 74)), (45, (60, 64, 69, 71)), (43, (58, 62, 67, 69)), (46, (58, 62, 65, 69)), (45, (61, 64, 67, 69)), (38, (62, 65, 69, 74))]
    for bar in range(16):
        r, ch = AC[bar % 8]; b0 = bar * 4; t = T(4 * B + .7); e = np.clip(t / .35, 0, 1) * (1 - np.clip((t - 4 * B) / .7, 0, 1))
        p.pune("baza", b0, filt(sum(saw(hz(m), t, .006) + .6 * np.sin(2 * np.pi * hz(m + 12) * t) for m in ch) / 4, 260, 1300) * e * (.85 + .15 * np.sin(2 * np.pi * t / (2 * B))), .5)
        for k, m in ((0, r), (1.5, r), (2, r + 12), (3, r + 7), (3.5, r + 12)): t = T(.34); p.pune("baza", b0 + k, sat(np.sin(2 * np.pi * hz(m) * t) + .7 * np.sin(2 * np.pi * hz(m + 12) * t + 1.2 * np.sin(2 * np.pi * hz(m) * t)) + .25 * np.sin(2 * np.pi * hz(m + 24) * t), 1.5) * env(t, .004, .13), .40)
        for k in range(16):   # picuri de sticlă, cu ecou la trei șaisprezecimi
            n = ch[(0, 2, 3, 1, 2, 3, 0, 3)[(k + bar) % 8]] + 12 + (12 if k % 8 in (3, 6) else 0)
            if (k * 5 + bar) % 8 in (1, 6): continue
            for e, v in ((0, 1), (.75, .38), (1.5, .16)): t = T(.5); p.pune("baza", b0 + k * .25 + e, clopot(hz(n), t, .13), .15 * v * (1.25 if k % 4 == 0 else 1))
        for k in (0, 2.5) if bar % 2 == 0 else (0, 1.75, 2.5): p.pune("tobe", b0 + k, toba(T(.34), 190, 48, .04, .11), .85)
        for k in (1, 3): t = T(.4); p.pune("tobe", b0 + k, sat(filt(zg(len(t)), 800, 6500) * env(t, .001, .085) + .5 * np.sin(sweep(t, 300, 180, .025)) * env(t, .001, .05), 1.5), .5); p.pune("tobe", b0 + k, clopot(2637, T(.3), .06, 1.41, 1.5), .10)
        for k in range(16): t = T(.05); p.pune("tobe", b0 + k * .25, filt(zg(len(t)), 6000) * env(t, .0006, .020 if k % 4 == 2 else .008), .20 if k % 4 == 2 else .11)
        if bar % 4 == 3:
            for k in range(8): p.pune("tobe", b0 + 2 + k * .25, clopot(hz(86 - 3 * k), T(.35), .07, 2.76, 2.5), .20)
        for k in range(8):
            m = r + (0, 0, 12, 0, 1 if bar % 4 == 3 else 0, 12, 0, 6 if bar % 8 == 6 else 7)[k]; t = T(.23); p.pune("sef", b0 + k * .5, sat(filt(saw(hz(m), t, .014), 180, 2800) + .5 * np.sign(np.sin(2 * np.pi * hz(m + 12) * t)) * np.exp(-t / .03), 2.4) * env(t, .003, .08), .36)
        for q in (0, .75, 1.5, 3): t = T(.42); p.pune("sef", b0 + q, sat(sum(clopot(hz(m + 12), t, .10, 1.41, 3.2) for m in (ch[0], ch[1], ch[0] + 6 if bar % 4 == 3 else ch[2])) / 2.4, 1.6), .32)
        if bar % 2 == 0: p.pune("sef", b0, bum(.7, 1900, 120, .12, 1.2, .1), .45)
    TEMA = [(0, 81, 1), (1, 77, .5), (1.5, 76, .5), (2, 74, 2), (4, 72, 1), (5, 74, 1), (6, 77, 2), (8, 79, 1.5), (9.5, 77, .5), (10, 76, 1), (11, 72, 1), (12, 69, 3.5), (16, 82, 1), (17, 81, .5), (17.5, 79, .5), (18, 74, 2), (20, 77, 2.5), (22.5, 76, .5), (23, 74, 1), (24, 73, 2), (26, 76, 1), (27, 79, 1), (28, 77, 3.5)]
    for rep in range(2):
        for b, m, d in TEMA:
            t = T(d * B + .5); f = hz(m + (12 if rep and b in (12, 28) else 0)); vib = 1 + .003 * np.sin(2 * np.pi * 4.6 * t) * np.clip((t - .25) / .3, 0, 1); ph = 2 * np.pi * np.cumsum(f * vib) / R
            x = (np.sin(ph) + .28 * np.sin(2 * ph) + .10 * np.sin(4 * ph)) * np.clip(t / .03, 0, 1) * np.exp(-t / (d * B * 1.8)) * (1 - np.clip((t - d * B) / .45, 0, 1)) * .8 + clopot(f, t, .28, 3.5, 2.0) * .55
            for e, v in ((0, 1), (.75, .34), (1.5, .18)): p.pune("tema", rep * 32 + b + e, x if e == 0 else filt(x, 600), .36 * v)
    p.gata()

LUMI = dict(centura=centura)
if __name__ == "__main__":
    for n in sys.argv[2:] or LUMI: LUMI[n]()
