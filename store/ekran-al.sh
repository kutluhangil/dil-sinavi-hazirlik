#!/bin/sh
# Draws the App Store and Google Play pictures from the app itself, in the sizes the stores ask for.
# Usage: store/ekran-al.sh   (needs flutter and ImageMagick)
set -eu
cd "$(dirname "$0")/../app"
OUT="$PWD/build/store-shots"
rm -rf "$OUT" ../store/ekranlar
mkdir -p "$OUT"
SHOTS_STORE=1 SHOTS_DIR="$OUT" flutter test test/shots_test.dart

for picture in "$OUT"/*.png; do
  file=$(basename "$picture" .png)
  screen=$(echo "$file" | grep -oE '[0-9]{2}-[a-z]+$')
  device=${file%"-$screen"}
  case $screen in 13-*) n=1 ;; 14-*) n=2 ;; 03-*) n=3 ;; 19-*) n=4 ;; 06-*) n=5 ;; 04-*) n=6 ;; esac
  mkdir -p "../store/ekranlar/$device"
  magick "$picture" -alpha off -quality 94 "../store/ekranlar/$device/$n-${screen#*-}.jpg" # Both stores refuse transparency.
done
