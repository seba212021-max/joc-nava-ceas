"""Scoate din rezultatul testelor capturile fiecărui pas și le dă nume citibile."""
import json, os, re, shutil, sys
src, out = sys.argv[1:3]
for t in json.load(open(f'{src}/manifest.json')):
    for a in t.get('attachments', []):
        f, n = a['exportedFileName'], a.get('suggestedHumanReadableName') or a['exportedFileName']
        if n.startswith(('Debug description', 'App UI hierarchy')): continue        # atașate de Xcode, nu de testele noastre
        n = re.sub(r'["<>:|*?\\/\r\n]', '', n)
        if f.lower().endswith(('.png', '.jpg', '.jpeg', '.heic')): n = re.sub(r'_\d+_[0-9A-F-]{36}', '', os.path.splitext(n)[0]); shutil.copy(f'{src}/{f}', f'{out}/test {n[:60]}.png'); print('captură:', n)
        elif f.lower().endswith('.txt'): shutil.copy(f'{src}/{f}', f"{out}/test {re.sub(r'_[0-9]+_[0-9A-F-]{36}', '', os.path.splitext(n)[0])[:60]}.txt")
