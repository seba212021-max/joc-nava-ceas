"""Verifică resursele: mărimi sub 2048, toate cadrele în pagină, secvențe fără goluri, sunetele cerute de cod."""
import json, os, re, struct, sys
A = 'Packages/Stelar/Sources/StelarJoc/Resources/'; J = json.load(open(A + 'Arta/atlas.json')); rau = []
def marime(p): d = open(p, 'rb').read(24); return struct.unpack('>II', d[16:24])
for f in os.listdir(A + 'Arta'):
    if f.endswith('.png'):
        w, h = marime(A + 'Arta/' + f)
        if max(w, h) > 2048: rau.append(f'{f}: {w} × {h}')
S = {}; NAVE = [n['id'] for n in json.load(open('Packages/Stelar/Sources/StelarCore/Resources/date/nave.json'))]; tot = 0
def tabel(J, cine):
    global tot; tot += len(J['cadre'])
    for n, w, h in J['pagini']:
        n = cine or n
        for f in [n] + ([] if n == 'fx' else [n + '_h']):
            if not os.path.exists(A + f'Arta/{f}.png') or marime(A + f'Arta/{f}.png') != (w, h): rau.append(f'pagina {f} lipsește sau nu are mărimea din tabel')
    for k, (p, x, y, w, h, *_) in J['cadre'].items():
        if x < 0 or y < 0 or x + w > J['pagini'][p][1] or y + h > J['pagini'][p][2]: rau.append(f'{cine} {k} iese din pagină')
        if '.' in k: a, b = k.split('.'); S.setdefault(cine + a, []).append(int(b))
tabel(J, '')
for n in NAVE:
    f = A + f'Arta/nava_{n}.json'
    if not os.path.exists(f): rau.append(f'lipsește imaginea navei {n}'); continue
    N = json.load(open(f)); tabel(N, 'nava_' + n)
    for o in range(N['trepte']):
        for b in range(N['viraje']):
            for c in ['corp', 'tunst', 'tundr'] + ['ranit'] * (o == 0):
                if f'{c}_{b}_{o}' not in N['cadre']: rau.append(f'{n}: lipsește {c}_{b}_{o}')
for t in json.load(open('Packages/Stelar/Sources/StelarCore/Resources/date/trofee.json')):
    if t['gata']:
        f = A + f"Arta/nava_trofeu_{t['id']}.json"
        if not os.path.exists(f): rau.append(f"lipsește trofeul {t['id']}")
        else: tabel(json.load(open(f)), 'nava_trofeu_' + t['id'])
D = 'Packages/Stelar/Sources/StelarCore/Resources/date/'; B = json.load(open(D + 'bosi.json'))
for fam in sorted({b['familie'] for b in B}):
    f = A + f'Arta/sef_{fam}.json'
    if not os.path.exists(f): rau.append(f'lipsește pagina bossului {fam}'); continue
    N = json.load(open(f)); tabel(N, 'sef_' + fam)
    if sum(k.startswith('corp.') for k in N['cadre']) != 8: rau.append(f'{fam}: corpul nu are 8 cadre')
    for b in B:
        for p in b['piese'] if b['familie'] == fam else []:
            if p['cadru'] not in N['cadre']: rau.append(f"{b['id']}: lipsește piesa {p['cadru']}")
            if 'orbita' not in p and p['cadru'] + '_x' not in N['cadre']: rau.append(f"{b['id']}: lipsește piesa ruptă {p['cadru']}")
for e in json.load(open(D + 'inamici.json')):
    if e['id'] + '.0' not in J['cadre']: rau.append(f"lipsește inamicul {e['id']}")
for a, b in S.items():
    if sorted(b) != list(range(len(b))): rau.append(f'secvența {a} are goluri')
cod = ''.join(open(os.path.join(d, f)).read() for d, _, F in os.walk('Packages/Stelar/Sources') for f in F if f.endswith('.swift'))
for n in set(re.findall(r'(?:suna|canta)\("(\w+)"', cod)):
    if not os.path.exists(A + f'Sunete/{n}.wav'): rau.append(f'lipsește sunetul {n}')
print(tot, 'cadre,', len(S), 'secvențe'); print('\n'.join(rau) or 'în regulă'); sys.exit(bool(rau))
