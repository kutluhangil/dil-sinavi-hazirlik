#!/bin/sh
# Draws the two README pictures from the app itself. Usage: docs/ekran-al.sh   (needs flutter and ImageMagick)
set -eu
cd "$(dirname "$0")/../app"
OUT="$PWD/build/readme-shots"
rm -rf "$OUT"
mkdir -p "$OUT"
SHOTS_DIR="$OUT" flutter test test/shots_test.dart --name 'pictures: (ios|duo|fold)$'

# frame <in> <out> <height> <corner>: the screen with round corners and a dark rim.
frame() {
  magick "$1" -resize "x$3" "$OUT/t.png"
  w=$(magick identify -format %w "$OUT/t.png")
  magick "$OUT/t.png" \( -size "${w}x$3" xc:black -fill white -draw "roundrectangle 0,0,$((w - 1)),$(($3 - 1)),$4,$4" \) -alpha off -compose CopyOpacity -composite "$OUT/t.png"
  magick -size "$((w + 14))x$(($3 + 14))" xc:none -fill '#0b1524' -draw "roundrectangle 0,0,$((w + 13)),$(($3 + 13)),$(($4 + 7)),$(($4 + 7))" "$OUT/t.png" -geometry +7+7 -compose over -composite "$2"
}
# row <out> <size> <pictures…>: framed screens side by side on the soft blue ground.
row() {
  to=$1 size=$2; shift 2
  magick "$@" -background none -gravity center -bordercolor none -border 6x0 +append "$OUT/row.png"
  magick -size "$size" gradient:'#f7faff'-'#cfdff2' "$OUT/row.png" -gravity center -compose over -composite -strip "$to"
}

for s in 03-bugun 13-kart 14-arka 04-ozet 06-profil; do frame "$OUT/ios-$s.png" "$OUT/f-$s.png" 512 42; done
row ../docs/ekran/telefon.png 1400x600 "$OUT/f-03-bugun.png" "$OUT/f-13-kart.png" "$OUT/f-14-arka.png" "$OUT/f-04-ozet.png" "$OUT/f-06-profil.png"
frame "$OUT/duo-03-bugun.png" "$OUT/f-1.png" 450 30
frame "$OUT/fold-14-arka.png" "$OUT/f-2.png" 466 30
row ../docs/ekran/katlanir.png 1400x560 "$OUT/f-1.png" "$OUT/f-2.png"
