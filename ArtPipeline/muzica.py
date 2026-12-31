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

def nebula():
    """Nebuloasa Vie: fa diez eolian cu sexta ridicată, 126 bpm, mers pe triolete. Inimă dublă, bas ud, clopoței de sticlă și o temă fredonată de un cor."""
    p = Piesa("nebula", 126); B = p.B; AC = [(42, (57, 61, 66, 68)), (42, (57, 61, 64, 68)), (47, (56, 59, 63, 66)), (45, (57, 61, 64, 68)), (42, (57, 61, 66, 68)), (40, (56, 59, 64, 66)), (38, (57, 61, 66, 69)), (37, (56, 61, 65, 68))]
    def clop(f, l, d=.16): t = T(l); return (np.sin(2 * np.pi * f * t + 1.6 * np.sin(2 * np.pi * f * 3.01 * t) * env(t, .001, .05)) + .22 * np.sin(2 * np.pi * f * 2 * t)) * env(t, .002, d)
    for bar in range(16):
        r, ch = AC[bar % 8]; b0 = bar * 4; t = T(4 * B + .8); e = np.clip(t / .35, 0, 1) * (1 - np.clip((t - 4 * B) / .8, 0, 1)); u = t / (4 * B)
        # perna: respiră odată cu lumina decorului
        x = sum(saw(hz(m), t, .012) + .6 * np.sin(2 * np.pi * hz(m) * t + .8 * np.sin(2 * np.pi * .7 * t + m)) for m in ch) / 4; p.pune("baza", b0, mov(x, 420, 1500, .5) * e * (.62 + .38 * np.sin(np.pi * (u * 2 % 1)) ** 2), .40)
        for k in range(12):   # basul pe triolete: lasă goluri, ca o înghițitură
            if k % 6 in (1, 4): continue
            m = r + (12 if k in (5, 11) else 7 if k == 8 else 0); t = T(.30); f = hz(m) * (1 + .5 * np.exp(-t / .018)); p.pune("baza", b0 + k / 3, sat(np.sin(2 * np.pi * np.cumsum(f) / R) + .55 * filt(saw(hz(m + 12), t, .006), 200, 1500) * env(t, .002, .05) + .3 * np.sin(2 * np.pi * hz(m + 12) * t), 1.9) * env(t, .004, .12), .38 if k % 3 == 0 else .29)
        for k in range(12):   # clopoței de sticlă
            if (k + bar) % 5 == 3: continue
            p.pune("baza", b0 + k / 3, clop(hz(ch[(k * 3 + bar) % 4] + (24 if k % 4 == 1 else 12)), .6), .085 if k % 3 else .12)
        for k in (0, 2): p.pune("tobe", b0 + k, toba(T(.34), 190, 46, .035, .11), .86); p.pune("tobe", b0 + k + 1 / 3, toba(T(.26), 150, 44, .03, .08), .50)   # inimă dublă
        for k in (1, 3): t = T(.40); p.pune("tobe", b0 + k, sat(filt(zg(len(t)), 900, 6500) * (env(t, .001, .05) + .35 * env(t, .012, .14)) + .5 * np.sin(sweep(t, 290, 175, .025)) * env(t, .001, .06), 1.6), .44)
        for k in range(12): t = T(.06); p.pune("tobe", b0 + k / 3, filt(zg(len(t)), 6000) * env(t, .0008, .024 if k % 3 == 2 else .009), .17 if k % 3 == 2 else .085)
        for k, f in ((2 / 3, 520), (5 / 3, 690), (10 / 3, 610)): t = T(.12); p.pune("tobe", b0 + k, np.sin(2 * np.pi * np.cumsum(f * (1 + 1.4 * t / .12)) / R) * np.sin(np.pi * t / .12) ** 2, .15)   # stropi
        if bar % 8 == 7:
            for k in range(6): p.pune("tobe", b0 + 2 + k / 3, toba(T(.28), 260 + 34 * k, 90, .035, .07), .36 + .06 * k)
        for k in range(12):   # luptă: bas ars pe triolete și un geamăt care urcă
            m = r + (0, 0, 12, 0, 1, 0, 0, 7, 0, 6, 0, 1)[k]; t = T(.20); p.pune("sef", b0 + k / 3, sat(filt(saw(hz(m), t, .018), 160, 2600), 3) * env(t, .003, .07), .34)
        for q in (0, 4 / 3, 8 / 3): p.pune("sef", b0 + q, toba(T(.42), 130, 40, .04, .15), .60)
        if bar % 2 == 0: t = T(8 * B); u = t / (8 * B); f = hz(r + 24) * (1 + .06 * u + .012 * np.sin(2 * np.pi * 4.6 * t)); p.pune("sef", b0, filt(sat(sum(np.sin(2 * np.pi * np.cumsum(f * q) / R) for q in (1, 1.498, 2.004)), 1.6), 300, 2600) * np.sin(np.pi * u) ** 1.5, .17); p.pune("sef", b0, bum(1.0, 1200, 90, .18, 1.2, .3), .42)
    TEMA = [(0, 73, 3), (3, 71, 1), (4, 69, 2), (6, 68, 1), (7, 66, 1), (8, 75, 3), (11, 73, 1), (12, 69, 2), (14, 71, 2), (16, 73, 2), (18, 76, 2), (20, 75, 2), (22, 71, 2), (24, 74, 3), (27, 73, 1), (28, 77, 2), (30, 73, 2)]
    for rep in range(2):
        for b, m, d in TEMA:
            t = T(d * B + .5); f = hz(m - (12 if rep == 0 else 0)); f = f * (1 - .03 * np.exp(-t / .05)); vib = 1 + .006 * np.sin(2 * np.pi * 5.1 * t) * np.clip((t - .3) / .4, 0, 1); a = np.clip(t / .09, 0, 1) * (1 - np.clip((t - d * B) / .45, 0, 1)); y = 0
            for q in (.994, 1.0, 1.007): ph = 2 * np.pi * np.cumsum(f * vib * q) / R; y = y + sum(np.sin(k * ph + q * k) * np.exp(-((k * f - 620) / 420) ** 2) * 1.0 + np.sin(k * ph) * .35 / k ** 2 for k in range(1, 9))   # cor: formant de „u-o”
            x = (y / 3 + .05 * filt(zg(len(t)), 900, 2600)) * a
            for e, v in ((0, 1), (2 / 3, .30), (4 / 3, .16)): p.pune("tema", rep * 32 + b + e, x if e == 0 else filt(x, 900), .32 * v)
            if rep: p.pune("tema", 32 + b, clop(hz(m + 12), 1.2, .35), .13)
    p.gata()

def orizont():
    """Orizontul Negru: do minor, 132 bpm, cu tobe la jumătate de tempo. Orgă de tuburi, un ceas care bate, bas care cade ca într-un puț și o temă largă, de despărțire."""
    p = Piesa("orizont", 132); B = p.B; AC = [(36, (60, 63, 67, 72)), (36, (60, 63, 68, 72)), (44, (60, 63, 68, 75)), (43, (59, 62, 67, 74)), (41, (60, 65, 68, 72)), (39, (58, 63, 67, 70)), (38, (60, 65, 68, 74)), (43, (59, 65, 67, 74))]
    def orga(f, t): return sum(np.sin(2 * np.pi * f * q * t + q) * a for q, a in ((.5, .5), (1, 1), (1.003, .6), (2, .55), (3, .22), (4, .30), (6, .10), (8, .12)))
    for bar in range(16):
        r, ch = AC[bar % 8]; b0 = bar * 4; t = T(4 * B + .9); e = np.clip(t / .10, 0, 1) * (1 - np.clip((t - 4 * B) / .9, 0, 1)); u = np.clip(t / (4 * B), 0, 1)
        x = sum(orga(hz(m), t) for m in ch) / 6 + .10 * filt(zg(len(t)), 1400, 4200) * np.exp(-t / .06); p.pune("baza", b0, filt(x, 180, 3200) * e * (.80 + .20 * np.sin(2 * np.pi * 5.2 * t)), .36)
        for k in range(16):   # orga rapidă, în șaisprezecimi: urcă și coboară fără oprire
            m = ch[(0, 1, 2, 3, 2, 1, 2, 3, 0, 2, 1, 3, 2, 3, 1, 2)[k]] + (12 if (k + bar) % 4 == 3 else 0); t = T(.26); p.pune("baza", b0 + k * .25, orga(hz(m), t) * env(t, .003, .07), .095 if k % 4 else .13)
        for k, l in ((0, 1.4), (1.5, .4), (2, 1.0), (3, .4), (3.5, .4)):   # basul: fiecare notă lungă cade puțin
            m = r + (12 if k == 3.5 else 7 if k == 3 else 0); t = T(l * B + .1); f = hz(m) * (1 + .35 * np.exp(-t / .02)) * (1 - .04 * np.clip(t / (l * B), 0, 1) ** 3 * (l > .9)); p.pune("baza", b0 + k, sat(np.sin(2 * np.pi * np.cumsum(f) / R) + .55 * np.sin(4 * np.pi * np.cumsum(f) / R) + .30 * filt(saw(hz(m + 12), t, .007), 250, 1400), 1.8) * env(t, .005, .16 + .12 * l), .40)
        for k in range(8):   # ceasul: tic, tac
            t = T(.09); f = 2350 if k % 2 == 0 else 1760; p.pune("tobe", b0 + k * .5, (np.sin(2 * np.pi * f * t) + .5 * np.sin(2 * np.pi * f * 2.71 * t)) * env(t, .0004, .012) + .4 * filt(zg(len(t)), 5000) * env(t, .0004, .004), .24 if k % 2 == 0 else .16)
        for k in (0, 1.75) if bar % 2 == 0 else (0, .75, 3.5): p.pune("tobe", b0 + k, toba(T(.45), 180, 40, .045, .16), .92 if k == 0 else .62)
        t = T(.75); p.pune("tobe", b0 + 2, sat(filt(zg(len(t)), 500, 6000) * (env(t, .001, .09) + .30 * env(t, .015, .26)) + .7 * np.sin(sweep(t, 230, 120, .03)) * env(t, .001, .10), 1.7), .56)   # o singură lovitură mare pe măsură
        for k in range(16): t = T(.05); p.pune("tobe", b0 + k * .25, filt(zg(len(t)), 7000) * env(t, .0006, .018 if k % 4 == 2 else .007), .13 if k % 4 == 2 else .06)
        if bar % 4 == 3: t = T(2 * B); p.pune("tobe", b0 + 2, mov(zg(len(t)), 300, 5200, 1.0) * (t / (2 * B)) ** 2.5, .30)   # aspirat spre măsura următoare
        for k in range(16):   # luptă: bas ars în șaisprezecimi și un cor de fier
            if k % 8 in (3, 6): continue
            m = r + (0, 0, 12, 0, 0, 1, 0, 0, 0, 12, 0, 0, 6, 0, 0, 1)[k]; t = T(.16); p.pune("sef", b0 + k * .25, sat(filt(saw(hz(m), t, .016), 150, 2800), 3.2) * env(t, .002, .055), .34)
        for q in (0, 1.5, 3): t = T(.55); p.pune("sef", b0 + q, sat(sum(filt(saw(hz(m), t, .010), 300, 2600) for m in (ch[0], ch[1], ch[2], r + 24)) / 2.2, 2.2) * env(t, .008, .15), .32); p.pune("sef", b0 + q, toba(T(.5), 120, 36, .05, .18), .55)
        if bar % 2 == 0: p.pune("sef", b0, bum(1.2, 900, 60, .25, 1.4, .2), .46)
        if bar % 4 == 2: t = T(8 * B); u = t / (8 * B); f = hz(r + 36) * 2 ** (-u * 7 / 12); p.pune("sef", b0, filt(sum(np.sin(2 * np.pi * np.cumsum(f * q) / R) for q in (1, 1.006, 1.5)), 300, 3200) * np.sin(np.pi * u) ** 1.2, .11)   # sirenă care cade
    TEMA = [(0, 79, 3), (3, 77, .5), (3.5, 75, .5), (4, 77, 2), (6, 75, 1), (7, 74, 1), (8, 72, 3), (11, 75, 1), (12, 74, 2.5), (14.5, 71, .5), (15, 67, 1), (16, 80, 3), (19, 79, .5), (19.5, 77, .5), (20, 79, 2), (22, 75, 2), (24, 77, 1.5), (25.5, 75, .5), (26, 74, 1), (27, 77, 1), (28, 74, 1), (29, 71, 1), (30, 72, 2)]
    for rep in range(2):
        for b, m, d in TEMA:
            t = T(d * B + .6); f = hz(m + (12 if rep and b in (0, 16) else 0)); vib = 1 + .005 * np.sin(2 * np.pi * 5.4 * t) * np.clip((t - .22) / .35, 0, 1); a = np.clip(t / .035, 0, 1) * np.exp(-t / (d * B * 2.6)) * (1 - np.clip((t - d * B) / .5, 0, 1)); y = 0
            for q in (.995, 1.0, 1.005): ph = 2 * np.pi * np.cumsum(f * vib * q) / R; y = y + sum(np.sin(k * ph + 2 * q * k) / k ** 1.25 for k in range(1, 8))   # coarde largi
            x = filt(y / 3 + .5 * np.sin(np.pi * np.cumsum(f * vib) / R * 1.0), 220, 4200) * a
            for e, v in ((0, 1), (.75, .30), (1.5, .17), (2.25, .09)): p.pune("tema", rep * 32 + b + e, x if e == 0 else filt(x, 700), .33 * v)
            if rep: t2 = T(d * B + .3); p.pune("tema", 32 + b, orga(hz(m - 12), t2) * np.clip(t2 / .03, 0, 1) * (1 - np.clip((t2 - d * B) / .3, 0, 1)), .07)
    p.gata()

LUMI = dict(centura=centura, forja=forja, nebula=nebula, orizont=orizont)
if __name__ == "__main__":
    for n in sys.argv[2:] or LUMI: LUMI[n]()
