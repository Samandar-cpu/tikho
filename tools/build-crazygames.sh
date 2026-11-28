#!/usr/bin/env bash
# Builds dist/quiet-cove-crazygames.zip: the game's single index.html with the CrazyGames SDK switched on.
set -euo pipefail
cd "$(dirname "$0")/.."
out=dist/quiet-cove-crazygames
rm -rf "$out" "$out.zip"; mkdir -p "$out"
sed 's|<title>|<script>window.TIKHO_CG = 1;</script>\n<title>|' games/quiet-cove/index.html > "$out/index.html"
(cd "$out" && zip -q -9 "../quiet-cove-crazygames.zip" index.html)
echo "built $out.zip ($(du -h "$out.zip" | cut -f1))"
