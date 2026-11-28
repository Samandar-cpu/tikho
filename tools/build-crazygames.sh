#!/usr/bin/env bash
# Builds the CrazyGames upload: a single index.html in dist/.
#   ./tools/build-crazygames.sh          basic launch: English by default, no SDK and no ads (ads are not allowed in basic launch)
#   ./tools/build-crazygames.sh full     full launch: the SDK v3 script tag is in the file, rewarded ads switched on
set -euo pipefail
cd "$(dirname "$0")/.."
mode="${1:-basic}"
v=$(grep -o "VERSION = '[0-9.]*'" games/quiet-cove/index.html | grep -o "[0-9.]*")
out="dist/quiet-cove-v$v-crazygames-$mode"
rm -rf "$out" "$out.zip"; mkdir -p "$out"
if [ "$mode" = full ]; then
  head='<script src="https://sdk.crazygames.com/crazygames-sdk-v3.js"></script>\n<script>window.TIKHO_CG = 1;</script>'
else
  head='<script>window.TIKHO_CG = 1; window.TIKHO_NO_SDK = 1;</script>'
fi
sed "s|<title>|$head\n<title>|" games/quiet-cove/index.html > "$out/index.html"
(cd "$out" && zip -q -9 "../$(basename "$out").zip" index.html)
echo "built $out.zip ($(du -h "$out.zip" | cut -f1))"
