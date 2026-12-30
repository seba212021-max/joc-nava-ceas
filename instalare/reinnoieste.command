#!/bin/bash
# Pentru Mac: compilează, semnează cu Apple ID-ul din Xcode și instalează peste jocul existent, pe iPhone și pe ceas.
set -euo pipefail
D="$HOME/Coroana Stelara"; REPO=https://github.com/seba212021-max/joc-nava-ceas; XG=2.45.4
xcodebuild -version >/dev/null 2>&1 || { echo "Instalează Xcode din App Store, deschide-l o dată și adaugă Apple ID-ul în Settings > Accounts."; exit 1; }
[ -d "$D/.git" ] && git -C "$D" pull --ff-only || git clone --depth 1 "$REPO" "$D"; cd "$D"
if ! command -v xcodegen >/dev/null; then
  [ -x .unelte/xcodegen/bin/xcodegen ] || { mkdir -p .unelte && curl -fsSL -o .unelte/x.zip "https://github.com/yonaskolb/XcodeGen/releases/download/$XG/xcodegen.zip" && unzip -qo .unelte/x.zip -d .unelte; }
  export PATH="$PWD/.unelte/xcodegen/bin:$PATH"
fi
xcodegen generate
if [ -z "${ECHIPA:-}" ]; then
  [ -f .unelte/echipa ] && ECHIPA=$(cat .unelte/echipa) || { read -rp "Team ID (Xcode > Settings > Accounts > echipa ta): " ECHIPA; mkdir -p .unelte; echo "$ECHIPA" > .unelte/echipa; }
fi
xcrun devicectl list devices; read -rp "Identificatorul iPhone-ului: " TEL; read -rp "Identificatorul ceasului: " CEAS
xcodebuild -project CoroanaStelara.xcodeproj -scheme PhoneHost -configuration Release -destination 'generic/platform=iOS' -derivedDataPath build -allowProvisioningUpdates -allowProvisioningDeviceRegistration DEVELOPMENT_TEAM="$ECHIPA" CODE_SIGN_STYLE=Automatic build
A=build/Build/Products/Release-iphoneos/PhoneHost.app
xcrun devicectl device install app --device "$TEL" "$A"; xcrun devicectl device install app --device "$CEAS" "$A/Watch/WatchApp.app"
echo "Gata. Cu Apple ID gratuit expiră: $(date -v+7d '+%d.%m.%Y %H:%M')"
