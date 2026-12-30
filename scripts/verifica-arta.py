"""Verifică resursele: mărimi sub 2048, toate cadrele în pagină, secvențe fără goluri, sunetele cerute de cod."""
import json, os, re, struct, sys
A = 'Packages/Stelar/Sources/StelarJoc/Resources/'; J = json.load(open(A + 'Arta/atlas.json')); rau = []
def marime(p): d = open(p, 'rb').read(24); return struct.unpack('>II', d[16:24])
for f in os.listdir(A + 'Arta'):
    if f.endswith('.png'):
        w, h = marime(A + 'Arta/' + f)
        if max(w, h) > 2048: rau.append(f'{f}: {w} × {h}')
for n, w, h in J['pagini']:
    if marime(A + f'Arta/{n}.png') != (w, h): rau.append(f'pagina {n} nu are mărimea din tabel')
S = {}
for k, (p, x, y, w, h, *_) in J['cadre'].items():
    if x < 0 or y < 0 or x + w > J['pagini'][p][1] or y + h > J['pagini'][p][2]: rau.append(f'{k} iese din pagină')
    if '.' in k: a, b = k.split('.'); S.setdefault(a, []).append(int(b))
for a, b in S.items():
    if sorted(b) != list(range(len(b))): rau.append(f'secvența {a} are goluri')
cod = ''.join(open(os.path.join(d, f)).read() for d, _, F in os.walk('Packages/Stelar/Sources') for f in F if f.endswith('.swift'))
for n in set(re.findall(r'(?:suna|canta)\("(\w+)"', cod)):
    if not os.path.exists(A + f'Sunete/{n}.wav'): rau.append(f'lipsește sunetul {n}')
print(len(J['cadre']), 'cadre,', len(S), 'secvențe'); print('\n'.join(rau) or 'în regulă'); sys.exit(bool(rau))
