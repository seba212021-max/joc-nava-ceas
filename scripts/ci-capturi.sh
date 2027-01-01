#!/bin/bash
# Pornește aplicația de ceas în simulatorul Series 10 (46 mm) și salvează capturi din scene fixe.
# Utilizare: ci-capturi.sh <DerivedData> <folder> ["scena scena ..."]
set -uo pipefail
DD="$1"; OUT="$2"; SCENE="${3:-start}"; mkdir -p "$OUT"; ID=ro.coroanastelara.joc.watchkitapp
T0=$(date +%s); say() { echo "[$(( $(date +%s) - T0 ))s] $*"; }
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
W=$(bash "$(dirname "$0")/simulator.sh") || exit 1
lim 90 xcrun simctl boot "$W"; lim 420 xcrun simctl bootstatus "$W" -b >/dev/null; say "simulator pornit"
lim 180 xcrun simctl install "$W" "$DD/Build/Products/Release-watchsimulator/WatchApp.app" || exit 1; say instalat
lim 240 xcrun simctl launch "$W" $ID -scena start >/dev/null || lim 240 xcrun simctl launch "$W" $ID -scena start >/dev/null
# Prima pornire își pregătește efectele grafice; pe o mașină lentă durează. Închis înainte de a termina, jocul ar fi oprit forțat de sistem și ar părea o cădere.
for k in $(seq 1 90); do P=$(lim 30 xcrun simctl get_app_container "$W" $ID data 2>/dev/null) && [ -f "$P/tmp/pornit" ] && break; sleep 2; done
[ -f "${P:-}/tmp/pornit" ] && say "joc pregătit" || say "jocul nu a spus că este pregătit în 3 minute"; sleep 3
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
case "$SCENE" in auto|haos) true;; *) false;; esac || { lim 120 xcrun simctl launch --terminate-running-process "$W" $ID -scena auto >/dev/null; sleep 45; }
D=$(lim 60 xcrun simctl get_app_container "$W" $ID data 2>/dev/null) && find "$D/Library/Application Support" "$D/tmp" -name '*.txt' -exec cp {} "$OUT/" \; 2>/dev/null
sleep 8; python3 "$(dirname "$0")/caderi.py" "$OUT" || { echo "Există rapoarte de închidere"; BAD=1; }
exit $BAD
