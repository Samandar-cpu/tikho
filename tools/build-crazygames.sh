#!/usr/bin/env bash
# Builds a CrazyGames upload: the game's single index.html in dist/, English by default, no links out.
#   ./tools/build-crazygames.sh [game] [basic|full]
#   game  — folder in games/ (default quiet-cove)
#   basic — basic launch: no SDK and no ads (ads are not allowed in basic launch)
#   full  — full launch: the SDK v3 script tag is in the file (rewarded ads where the game supports them)
set -euo pipefail
cd "$(dirname "$0")/.."
game=quiet-cove; mode=basic
for a in "$@"; do case "$a" in basic|full) mode="$a";; *) game="$a";; esac; done
src="games/$game/index.html"; [ -f "$src" ] || { echo "no such game: $game"; exit 1; }
v=$(grep -o "VERSION = '[0-9.]*'" "$src" | head -1 | grep -o "[0-9.]*" || echo 0)
out="dist/$game-v$v-crazygames-$mode"
rm -rf "$out" "$out.zip"; mkdir -p "$out"
if [ "$mode" = full ]; then
  head='<script src="https://sdk.crazygames.com/crazygames-sdk-v3.js"></script>\n<script>window.TIKHO_CG = 1;</script>'
else
  head='<script>window.TIKHO_CG = 1; window.TIKHO_NO_SDK = 1;</script>'
fi
sed "s|<title>|$head\n<title>|" "$src" > "$out/index.html"
(cd "$out" && zip -q -9 "../$(basename "$out").zip" index.html)
echo "built $out.zip ($(du -h "$out.zip" | cut -f1))"
