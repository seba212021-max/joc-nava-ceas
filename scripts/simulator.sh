#!/bin/bash
# Găsește simulatorul Series 10 (46 mm) sau îl creează și îi scrie UDID-ul. Imaginile noi de Mac nu îl mai au gata făcut.
set -euo pipefail
NAME="Apple Watch Series 10 (46mm)"
W=$(xcrun simctl list devices available -j | python3 -c "
import json,sys
d=json.load(sys.stdin)['devices']; r=sorted((k,x['udid']) for k in d for x in d[k] if x['name']==sys.argv[1]); print(r[-1][1] if r else '')" "$NAME")
if [ -z "$W" ]; then T=$(xcrun simctl list devicetypes | grep -F "$NAME" | sed -E 's/.*\((com[^)]*)\).*/\1/' | head -1); W=$(xcrun simctl create "$NAME" "$T" | tail -1); fi
[ -n "$W" ] || { echo "Lipsește simulatorul $NAME" >&2; exit 1; }
echo "$W"
