#!/usr/bin/env bash
# Renders the moving pictures of the tour's effects that
# `doc/data_display/tour_effects.md` shows.
#
#     ./tool/shoot_effects.sh
#
# Animated WebP rather than GIF: a GIF has 256 colours and no half-transparent
# edge, and comes out several times as large.
set -euo pipefail
cd "$(dirname "$0")/.."

command -v img2webp >/dev/null || { echo "img2webp not found (brew install webp)"; exit 1; }

out=tool/screenshots/out/effects
rm -rf "$out"
flutter test tool/screenshots/effects_test.dart

mkdir -p doc/effects
ls "$out" | xargs -P 6 -I {} sh -c \
  'img2webp -loop 0 -lossy -q 72 -m 4 -d 40 '"$out"'/{}/*.png -o doc/effects/{}.webp >/dev/null 2>&1 && echo "✓ doc/effects/{}.webp"'
du -ch doc/effects/*.webp | tail -1
