"""Trofeele Endless, modelate 3D și rotite din coroană, plus platoul Hangarului.
python3 trofee.py <iesire> <bronz|argint|aur|platou> [cadre]
Un trofeu este o pagină ca a unei nave: `corp_<viraj>_0`, cu 24 de poziții pe o rotire completă."""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

W, H, N = 176, 224, 24
SUS = 66.0   # cât este aplecat obiectul spre cameră: se văd și fața, și gura cupei
out, care = sys.argv[1:3]; sel = [int(q) for q in sys.argv[3].split()] if len(sys.argv) > 3 else None
os.makedirs(out, exist_ok=True); reset(); studio(.62); root = empty("root"); g = empty("g", root)
V = lambda prof, mat, at=(0, 0, 0), par=None, m=64: tube("t", prof, mat, par or g, at, axis="Z", m=m, cap=prof[0][1] < .03 or prof[-1][1] < .03)


def soclu(piatra, metal, raza=.92):
    V([(-2.30, .02), (-2.30, raza), (-2.22, raza + .03), (-2.02, raza + .03), (-1.96, raza * .94), (-1.92, raza * .80), (-1.70, raza * .74), (-1.64, raza * .70), (-1.64, .02)], piatra)
    V([(-2.03, raza + .05), (-1.99, raza + .055), (-1.95, raza * .97)], metal); V([(-1.66, raza * .72), (-1.62, raza * .73), (-1.58, raza * .62), (-1.58, .02)], metal)


def bronz():
    """Cupa grea, cu două flăcări drept toarte și un jar aprins înăuntru."""
    br = hull("bronz", "#b8713a", metal=.95, rough=.24, panel=.0, wear=.15, line=.0); inc = plain("inchis", "#5a3018", .9, .34); lu = glow("jar", "#ff8a2a", 5.5); p = plain("piatra", "#1b1d24", .1, .22, 1)
    soclu(p, br); V([(-1.60, .52), (-1.50, .40), (-1.30, .19), (-1.05, .15), (-.95, .25), (-.85, .25), (-.78, .15), (-.60, .20)], br)
    V([(-.62, .16), (-.50, .46), (-.20, .78), (.25, .95), (.80, 1.02), (1.10, 1.10), (1.16, 1.12), (1.18, 1.06), (1.10, .98), (.80, .92), (.3, .84)], br); V([(.18, .955), (.24, .99), (.36, 1.0), (.42, .985)], inc); V([(.84, .03), (.80, .88), (.70, .90)], lu)
    for q in (-1, 1):
        e = empty("h", g, (0, 0, 0)); e.rotation_euler = (math.radians(90), 0, 0 if q > 0 else math.pi)
        plate("flacara", [(.80, -.30), (1.12, -.36), (1.44, -.10), (1.52, .30), (1.40, .62), (1.62, 1.00), (1.66, 1.55), (1.40, 1.18), (1.20, .92), (1.16, .60), (1.26, .28), (1.18, .02), (1.0, -.08), (.84, -.10)], -.17, .17, br, e, bevel=.08, top=.80)
    for k in range(14):   # cărbunii; flacăra vie o adaugă jocul
        a = k * 2.4; r = .20 * math.sqrt(k); ball("jar", .15 + .05 * (k % 3), (r * math.cos(a), r * math.sin(a), .92), lu if k % 3 else inc, g, (1, 1, .75), 20)


def argint():
    """Un strop de mercur prins în inele care se rotesc unul în altul."""
    ar = hull("argint", "#f4f8ff", metal=.86, rough=.12, panel=.0, wear=.05, line=.0); inc = plain("inchis", "#8ea0bf", .8, .22); lu = glow("lumina", "#7fd8ff", 4.6); p = plain("piatra", "#10141f", .1, .2, 1)
    soclu(p, ar, .86); V([(-1.60, .46), (-1.48, .30), (-1.20, .13), (-.90, .10), (-.76, .20), (-.70, .30), (-.66, .12)], ar)
    # stropul: o formă lichidă, cu unde
    vs, fs = [], []; NU, NV = 72, 44
    for j in range(NV + 1):
        v = j / NV; th = math.pi * v; r = .80 * math.sin(th) ** (1.15 if v < .5 else .9); z = .30 - .86 * math.cos(th) if v > .5 else .30 - .82 * math.cos(th)
        if v > .5: z += .55 * (v - .5) ** 2 * 4 * .55
        for i in range(NU): a = 2 * math.pi * i / NU; k = 1 + .055 * math.sin(3 * a + 5 * v) * math.sin(th) + .035 * math.sin(2 * a - 9 * v) * math.sin(th); vs.append((r * k * math.cos(a), r * k * math.sin(a), z))
    for j in range(NV):
        for i in range(NU): a, b = j * NU + i, j * NU + (i + 1) % NU; fs.append((a, b, b + NU, a + NU))
    add("strop", vs, fs, ar, g, sub=1)
    for (rx, ry, R, w) in ((68, 14, 1.12, .085), (-58, 40, 1.34, .070)):
        e = empty("inel", g, (0, 0, .34)); e.rotation_euler = (math.radians(rx), math.radians(ry), 0); V([(-w, R - .035), (-w, R + .02), (-w * .5, R + .06), (w * .5, R + .06), (w, R + .02), (w, R - .035), (-w, R - .035)], inc if R > 1.2 else ar, par=e, m=96)
        for k in range(4): a = k * math.pi / 2 + .4; ball("nod", .085, ((R + .05) * math.cos(a), (R + .05) * math.sin(a), 0), lu, e)


def aur():
    """Coroana: raze înalte cu pietre, un miez de lumină care plutește deasupra."""
    au = hull("aur", "#f0b63c", metal=1.0, rough=.16, panel=.0, wear=.08, line=.0); inc = plain("inchis", "#8a5a14", .95, .3); lu = glow("miez", "#fff0b0", 5.0); al = glow("piatra", "#52c8ff", 3.0); p = plain("piatra0", "#171218", .1, .2, 1)
    soclu(p, au); V([(-1.60, .50), (-1.46, .34), (-1.20, .16), (-.98, .16), (-.90, .28), (-.80, .28), (-.72, .18), (-.52, .50), (-.44, .80)], au)
    V([(-.46, .74), (-.44, .86), (-.36, .92), (-.22, .92), (-.14, .87), (-.14, .78), (-.40, .72)], au); V([(-.34, .925), (-.29, .955), (-.24, .925)], inc)
    for k in range(8):
        a = k * math.pi / 4; e = empty("r", g, (0, 0, 0)); e.rotation_euler = (math.radians(90), 0, a); mare = k % 2 == 0; h = 1.42 if mare else .92
        plate("raza", [(-.36, -.20), (.36, -.20), (.34, .12), (.22, .50), (.03, h), (-.03, h), (-.22, .50), (-.34, .12)], -.98, -.80, au, e, bevel=.04, top=.82); ball("vf", .085 if mare else .065, (0, h + .03, -.885), au, e); ball("piatra", .12 if mare else .08, (0, .14, -.985), al, e, (1, 1.5, .6))
    ball("soare", .36, (0, 0, .62), lu, g); e = empty("orb", g, (0, 0, .62)); e.rotation_euler = (math.radians(24), math.radians(12), 0); V([(-.03, .52), (-.03, .59), (.03, .59), (.03, .52), (-.03, .52)], au, par=e, m=72)


def platou():
    """Masa rotundă a Hangarului, văzută din același unghi; luminile de pe margine se aprind în joc."""
    c = hull("masa", "#4a5468", metal=.7, rough=.28, panel=.45, wear=.3, line=.7); inc = plain("inc", "#161b26", .5, .35); ot = plain("ot", "#a9b6cc", 1, .22)
    V([(-.55, 1.6), (-.50, 2.10), (-.18, 2.34), (-.10, 2.36), (-.02, 2.30), (0, 2.20), (0, 1.80)], c, m=96); V([(-.012, 1.82), (.012, 1.78), (.012, 1.60), (-.01, 1.56)], ot, m=96); V([(-.02, 1.58), (-.02, .02)], inc, m=96); V([(.01, 1.10), (.02, 1.06), (.01, 1.02)], ot, m=96); V([(.0, .42), (.03, .38), (.03, .02)], c)
    for k in range(12): a = k * math.pi / 6; e = empty("d", g, (0, 0, 0)); e.rotation_euler = (0, 0, a); plate("dinte", [(1.86, -.13), (2.16, -.15), (2.16, .15), (1.86, .13)], -.01, .035, inc, e, bevel=.015)


globals()[care]()
def randeaza(nume): c, m = bake(shot()); np.savez_compressed(f"{out}/{nume}.npz", c=c, m=m)
if care == "platou":
    camera(176, 96); root.rotation_euler = (-math.radians(62), 0, 0); bpy.context.view_layer.update(); randeaza("platou")
else:
    camera(W, H, (0, .06)); g.scale = (1.0,) * 3
    for k in range(N):
        if sel and k not in sel: continue
        root.rotation_euler = (-math.radians(SUS), 0, 0); g.rotation_euler = (0, 0, 2 * math.pi * k / N); bpy.context.view_layer.update(); randeaza(f"corp_{k}_0")
    z = [0.0, 0.0]; json.dump({f"{k},0": {"tun": [z, z], "motor": [], "varf": [], "bot": z, "miez": z} for k in range(N)}, open(f"{out}/ancore_0.json", "w"))
