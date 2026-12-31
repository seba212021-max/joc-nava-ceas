#!/bin/bash
# Pune capturile pe ramură, ca să poată fi privite: pune-capturi.sh <dosar> <nume> <jpg|png>
set -uo pipefail
D="capturi/ci/$2"; T=$(mktemp -d); cp "$1"/*.png "$1"/*.txt "$T/" 2>/dev/null
ls "$T"/*.png >/dev/null 2>&1 || { echo "Nicio captură nouă: rămân cele dinainte"; exit 0; }
git config user.name "github-actions[bot]"; git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
for k in 1 2 3 4 5; do
  git fetch -q origin "$GITHUB_REF_NAME" && git reset -q --hard FETCH_HEAD; rm -rf "$D"; mkdir -p "$D"
  for f in "$T"/*.png; do [ -f "$f" ] || continue; if [ "$3" = jpg ]; then sips -s format jpeg -s formatOptions 92 "$f" --out "$D/$(basename "${f%.png}").jpg" >/dev/null; else cp "$f" "$D/"; fi; done
  cp "$T"/*.txt "$D/" 2>/dev/null; git add -A -f "$D"; git diff --cached --quiet && exit 0
  git commit -qm "Capturi ($2) pentru ${GITHUB_SHA:0:7} [skip ci]"; git push -q origin "HEAD:$GITHUB_REF_NAME" && exit 0; sleep $((RANDOM % 7 + 2))
done; exit 1
