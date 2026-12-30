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

def nicovala(t, f=1180, d=.09): return sum(np.sin(2 * np.pi * f * k * t) * env(t, .0005, d / (1 + .5 * i)) * a for i, (k, a) in enumerate(((1, .8), (1.47, .6), (2.09, .5), (2.76, .35), (4.07, .2)))) + filt(zg(len(t)), 3000) * env(t, .0004, .006) * .6
def forja():
    """Forja Solară: mi frigian, 138 bpm. Tobe de topitorie, nicovale, bas încins și o temă de alămuri."""
    p = Piesa("forja", 138); B = p.B; AC = [(40, (59, 64, 67)), (40, (59, 64, 67)), (41, (60, 65, 69)), (40, (59, 64, 67)), (43, (59, 62, 67)), (41, (60, 65, 69)), (38, (57, 62, 65)), (40, (59, 64, 68))]
    for bar in range(16):
        r, ch = AC[bar % 8]; b0 = bar * 4; t = T(4 * B + .5); e = np.clip(t / .12, 0, 1) * (1 - np.clip((t - 4 * B) / .5, 0, 1))
        p.pune("baza", b0, filt(sum(saw(hz(m), t, .009) for m in ch) / 3, 240, 1100) * e * (.65 + .35 * np.abs(np.sin(np.pi * t / B)) ** .6), .42)
        p.pune("baza", b0, filt(zg(len(t)), 500, 1500) * e * (.4 + .3 * np.sin(2 * np.pi * t / (4 * B))), .07)   # cuptorul care suflă pe dedesubt
        for k in range(8):   # galop: optime, două șaisprezecimi
            for o, v in (((0, 1),) if k % 2 == 0 else ((0, .8), (.25, .7))):
                m = r + (12 if k in (3, 7) else 0); t = T(.24); p.pune("baza", b0 + k * .5 + o, sat(np.sin(2 * np.pi * hz(m) * t + 1.8 * np.sin(2 * np.pi * hz(m) * t) * np.exp(-t / .05)) + .7 * np.sin(2 * np.pi * hz(m + 12) * t) + .3 * np.sin(2 * np.pi * hz(m + 24) * t), 2) * env(t, .003, .085), .36 * v)
        for k in (0, 1, 2, 3) if bar % 4 != 3 else (0, 1, 2, 2.75, 3, 3.5): p.pune("tobe", b0 + k, toba(T(.30), 230, 52, .03, .085), .85)
        for k in (1, 3): t = T(.36); p.pune("tobe", b0 + k, sat(filt(zg(len(t)), 700, 5500) * env(t, .001, .075) + .6 * np.sin(sweep(t, 340, 190, .02)) * env(t, .001, .05), 1.8), .50)
        for k, v in ((.5, .20), (1.75, .13), (2.5, .20), (3.75, .15)): p.pune("tobe", b0 + k, nicovala(T(.45), 1180 if (bar + int(k)) % 2 else 1575), v)
        for k in range(16): t = T(.05); p.pune("tobe", b0 + k * .25, filt(zg(len(t)), 5200) * env(t, .0006, .022 if k % 4 == 2 else .009), .19 if k % 4 == 2 else .10)
        if bar % 8 == 7:
            for k in range(8): p.pune("tobe", b0 + 2 + k * .25, toba(T(.25), 420 - 28 * k, 120, .03, .06), .35 + .05 * k)
        for k in range(16):   # fierăstrău de luptă
            m = r + 12 + (0, 0, 1, 0, 0, 7, 0, 6, 0, 0, 1, 0, 8, 7, 5, 1)[k]; t = T(.13); p.pune("sef", b0 + k * .25, sat(filt(saw(hz(m), t, .016), 220, 3200), 3) * env(t, .002, .045), .30)
        for q in (0, 1.5, 3): t = T(.55); p.pune("sef", b0 + q, sat(filt(sum(saw(hz(m), t, .012) for m in (r + 12, r + 19, r + 24)), 200, 2400), 2.2) * env(t, .006, .16), .34); p.pune("sef", b0 + q, nicovala(T(.5), 880, .14), .22)
        if bar % 2 == 0: p.pune("sef", b0, bum(.8, 1800, 110, .14, 1.3, .3), .45)
    TEMA = [(0, 76, 1.5), (1.5, 77, .5), (2, 79, 1), (3, 77, 1), (4, 76, 2.5), (6.5, 74, .5), (7, 72, 1), (8, 74, 1.5), (9.5, 76, .5), (10, 77, 2), (12, 76, 3.5), (16, 79, 1.5), (17.5, 81, .5), (18, 83, 2), (20, 81, 1), (21, 79, 1), (22, 77, 2), (24, 74, 1), (25, 77, 1), (26, 81, 1.5), (27.5, 79, .5), (28, 80, 3.5)]
    for rep in range(2):
        for b, m, d in TEMA:
            t = T(d * B + .25); f = hz(m - (12 if rep == 0 and b < 16 else 0)); vib = 1 + .005 * np.sin(2 * np.pi * 5.4 * t) * np.clip((t - .2) / .25, 0, 1); ph = 2 * np.pi * np.cumsum(f * vib) / R; br = 1 + 3.0 * np.clip(t / .06, 0, 1) * np.exp(-t / .5)
            x = sum(np.sin(k * ph) / k ** (2.3 - .28 * br) for k in range(1, 8)) * np.clip(t / .025, 0, 1) * np.exp(-t / (d * B * 2.4)) * (1 - np.clip((t - d * B) / .22, 0, 1)) + sat(filt(((ph / 2 / np.pi) % 1) * 2 - 1, 400, 2600), 1.5) * env(t, .02, d * B) * .25
            for e, v in ((0, 1), (.5, .26), (1, .13)): p.pune("tema", rep * 32 + b + e, x if e == 0 else filt(x, 700), .30 * v)
    p.gata()

LUMI = dict(centura=centura, forja=forja)
if __name__ == "__main__":
    for n in sys.argv[2:] or LUMI: LUMI[n]()
