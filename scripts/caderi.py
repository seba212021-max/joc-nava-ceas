"""Rapoartele de închidere ale jocului, pe înțeles: caderi.py <dosar de ieșire>. Iese cu 1 dacă există vreunul."""
import glob, json, os, sys
out, n = sys.argv[1], 0; os.makedirs(out, exist_ok=True)
for f in sorted(glob.glob(os.path.expanduser('~/Library/Logs/DiagnosticReports/**/WatchApp*'), recursive=True)):
    try: d = json.loads(open(f, errors='replace').read().split('\n', 1)[1])
    except Exception as e: print(f, e); continue
    L = [str(d.get('exception')), str(d.get('termination')), str(d.get('asi')), 'fir: ' + str(d.get('faultingThread'))]
    for t in d.get('threads', []):
        if not t.get('triggered'): continue
        for x in t.get('frames', [])[:60]:
            i = d['usedImages'][x['imageIndex']].get('name', '?') if x.get('imageIndex') is not None else '?'
            L.append(f"  {i}  {x.get('symbol', hex(x.get('imageOffset', 0)))}  {os.path.basename(x.get('sourceFile', ''))}:{x.get('sourceLine', '')}")
    n += 1; open(f'{out}/cadere {n}.txt', 'w').write('\n'.join(L)); print('\n'.join(L))
sys.exit(1 if n else 0)
