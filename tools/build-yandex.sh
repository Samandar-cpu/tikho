#!/usr/bin/env bash
# Builds a Yandex Games upload: dist/<game>-v<VERSION>-yandex.zip with index.html at the root.
#   ./tools/build-yandex.sh [game]   (default bee-kingdom)
# The page gets the SDK by a relative path (/sdk.js, served by Yandex) and window.TIKHO_YA = 1:
# language from the SDK, LoadingAPI.ready, gameplay markup, pause events, ads, no links out.
set -euo pipefail
cd "$(dirname "$0")/.."
game=${1:-bee-kingdom}
src="games/$game/index.html"; [ -f "$src" ] || { echo "no such game: $game"; exit 1; }
grep -q "TIKHO_YA" "$src" || { echo "$game has no Yandex Games support yet"; exit 1; }
v=$(grep -o "VERSION = '[0-9.]*'" "$src" | head -1 | grep -o "[0-9.]*" || echo 0)
out="dist/$game-v$v-yandex"
rm -rf "$out" "$out.zip"; mkdir -p "$out"
sed 's|<title>|<script src="/sdk.js"></script>\n<script>window.TIKHO_YA = 1;</script>\n<title>|' "$src" > "$out/index.html"
(cd "$out" && zip -q -9 "../$(basename "$out").zip" index.html)
echo "built $out.zip ($(du -h "$out.zip" | cut -f1))"
