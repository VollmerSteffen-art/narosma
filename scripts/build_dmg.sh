#!/bin/bash
# Packs build/Narosma.app into build/Narosma.dmg – the file people download.
# The name stays "Narosma.dmg" for every version, so the website link never has to change.
set -euo pipefail
cd "$(dirname "$0")/.."

[ -d build/Narosma.app ] || ./scripts/build_app.sh

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -R build/Narosma.app "$STAGE/"
ln -s /Applications "$STAGE/Programme"

rm -f build/Narosma.dmg
hdiutil create -volname "Narosma" -srcfolder "$STAGE" -ov -format UDZO build/Narosma.dmg >/dev/null

echo "Fertig: build/Narosma.dmg"
shasum -a 256 build/Narosma.dmg
