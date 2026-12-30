#!/bin/bash
# Verifică structura IPA-ului: aplicația de ceas, identificatorii și arhitectura.
set -euo pipefail
T=$(mktemp -d); unzip -q "$1" -d "$T"; A="$T/Payload/PhoneHost.app"; W="$A/Watch/WatchApp.app"; g() { /usr/libexec/PlistBuddy -c "Print :$2" "$1/Info.plist"; }
test -d "$W" || { echo "Aplicația de ceas lipsește din IPA"; exit 1; }
I=$(g "$A" CFBundleIdentifier); [ "$I" = ro.coroanastelara.joc ]; [ "$(g "$W" CFBundleIdentifier)" = "$I.watchkitapp" ]
[ "$(g "$W" WKCompanionAppBundleIdentifier)" = "$I" ]; [ "$(g "$W" WKApplication)" = true ]
[ ! -d "$A/PlugIns" ] && [ ! -d "$W/PlugIns" ]
R=$(lipo -archs "$W/WatchApp"); echo "Arhitecturi ceas: $R; iPhone: $(lipo -archs "$A/PhoneHost")"; grep -q arm64 <<<"$R"
find "$W" -path '*Arta*' -name '*.png' | grep -q . || { echo "Grafica lipsește din aplicația de ceas"; exit 1; }
[ "$(g "$A" CFBundleShortVersionString)" = "$(g "$W" CFBundleShortVersionString)" ]; echo "IPA corect: $I, versiunea $(g "$A" CFBundleShortVersionString) ($(g "$A" CFBundleVersion))"; du -sh "$W"
