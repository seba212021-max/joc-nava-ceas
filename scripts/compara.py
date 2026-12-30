"""Compară cadrele desenate de SpriteKit (stelar-poze, pe Mac) cu aceleași cadre desenate cu WebGL pe Linux.
python3 scripts/compara.py <dosar cu poze> <dosar temporar>"""
import glob, os, subprocess, sys
import numpy as np
from PIL import Image
src, tmp = sys.argv[1:3]; os.makedirs(tmp, exist_ok=True); R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); rau = 0
# numele fișierului pierde „:” și „/”, deci scena se ia din lista după care s-au făcut pozele
scene = {q.replace(':', '_').replace('/', '_'): q.split('@')[0] for q in open(R + '/scripts/poze.txt').read().split()}
for f in sorted(glob.glob(src + '/*@*.png')):
    n, t = os.path.basename(f)[:-4].split('@'); s = scene.get(n + '@' + t)
    if not s: print('sar    ', os.path.basename(f), '(nu mai este în poze.txt)'); continue
    k = int(float(t) * 60); subprocess.run([R + '/Packages/Stelar/.build/release/stelar-tool', 'cadre', R + '/Packages/Stelar/Sources/StelarJoc/Resources/Arta/atlas.json', tmp + '/x.bin', s, str((k - 1) / 60), str(1 / 60 + 1e-6)], check=True, stdout=subprocess.DEVNULL)
    d = f'{tmp}/{n}'; subprocess.run(['node', R + '/scripts/previzualizare.mjs', tmp + '/x.bin', d], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    a = np.asarray(Image.open(f).convert('RGB')).astype(int); w = sorted(glob.glob(d + '/*.png'))[0]; b = np.asarray(Image.open(w).convert('RGB')).astype(int); D = np.abs(a - b)
    m, far = D.mean(), 100 * (D.max(-1) > 40).mean(); ok = m < 3 and far < 2; rau += not ok; print('ok    ' if ok else 'DIFERĂ', os.path.basename(f), f'medie {m:.2f}, departe {far:.2f}%')
    Image.fromarray(np.concatenate([a, b, np.clip(D * 3, 0, 255)], 1).astype(np.uint8)).save(f'{tmp}/{n}@{t}.png')
sys.exit(rau > 0)
