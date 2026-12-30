#!/bin/bash
# Pornește aplicația de ceas în simulatorul Series 10 (46 mm) și salvează capturi din scene fixe.
# Utilizare: ci-capturi.sh <DerivedData> <folder> ["scena scena ..."]
set -uo pipefail
DD="$1"; OUT="$2"; SCENE="${3:-start}"; mkdir -p "$OUT"; ID=ro.coroanastelara.joc.watchkitapp; NAME="Apple Watch Series 10 (46mm)"
T0=$(date +%s); say() { echo "[$(( $(date +%s) - T0 ))s] $*"; }
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
W=$(xcrun simctl list devices available -j | python3 -c "
import json,sys
d=json.load(sys.stdin)['devices']; r=sorted((k,x['udid']) for k in d for x in d[k] if x['name']==sys.argv[1]); print(r[-1][1] if r else '')" "$NAME")
if [ -z "$W" ]; then T=$(xcrun simctl list devicetypes | grep -F "$NAME" | sed -E 's/.*\((com[^)]*)\).*/\1/' | head -1); W=$(xcrun simctl create "$NAME" "$T" | tail -1); fi
[ -n "$W" ] || { echo "Lipsește simulatorul $NAME"; exit 1; }
lim 90 xcrun simctl boot "$W"; lim 420 xcrun simctl bootstatus "$W" -b >/dev/null; say "simulator pornit"
lim 180 xcrun simctl install "$W" "$DD/Build/Products/Release-watchsimulator/WatchApp.app" || exit 1; say instalat
lim 240 xcrun simctl launch "$W" $ID -scena start >/dev/null || lim 240 xcrun simctl launch "$W" $ID -scena start >/dev/null; sleep 12
BAD=0
for s in $SCENE; do F="$OUT/$(tr ":@" "__" <<<"$s").png"
  ok=0
  for k in 1 2; do lim 120 xcrun simctl launch --terminate-running-process "$W" $ID -scena "$s" >/dev/null && { ok=1; break; }; done
  sleep "${ASTEAPTA:-5}"
  for k in 1 2 3 4; do lim 60 xcrun simctl io "$W" screenshot "$F" >/dev/null 2>&1 && [ "$(stat -f %z "$F")" -gt 30000 ] && break; sleep 3; done
  viu=""; for k in 1 2 3; do viu=$(lim 30 xcrun simctl spawn "$W" launchctl list 2>/dev/null); case "$viu" in *"$ID"*) break;; esac; sleep 1; done   # fără „grep -q”: închide conducta și pare eroare
  case "$viu" in *"$ID"*) true;; *) false;; esac || { say "$s: aplicația nu mai rulează"; ok=0; }
  [ $ok = 1 ] && say "$s" || { say "EROARE $s"; BAD=1; }
done
# câteva zeci de secunde de joc automat, pentru noduri, desenări și memorie
[ "$SCENE" = auto ] || { lim 120 xcrun simctl launch --terminate-running-process "$W" $ID -scena auto >/dev/null; sleep 45; }
D=$(xcrun simctl get_app_container "$W" $ID data 2>/dev/null) && find "$D/Library/Application Support" "$D/tmp" -name '*.txt' -exec cp {} "$OUT/" \; 2>/dev/null
cp ~/Library/Logs/DiagnosticReports/WatchApp* "$OUT/" 2>/dev/null && { echo "Există rapoarte de închidere"; BAD=1; }
exit $BAD
