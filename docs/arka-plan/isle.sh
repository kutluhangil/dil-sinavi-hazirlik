#!/bin/sh
# Prepares generated backgrounds for the app: twice the size, crisp lines, one flat paper color.
#   docs/arka-plan/isle.sh gelen/wp_09_kelime_denizi.jpg ...
set -eu
cd "$(dirname "$0")"
for f in "$@"; do
  name=$(basename "$f" .jpg)
  # Light and dark drawings have their own paper color.
  bright=$(magick "$f" -crop 100x10%+0+0 -colorspace Gray -format '%[fx:mean>0.5]' info:)
  if [ "$bright" = 1 ]; then paper='#F9F9F7'; else paper='#1F1E1D'; fi
  magick "$f" -filter Lanczos -resize 1512x -unsharp 0x1.6+1.1+0.02 \
    -bordercolor "$paper" -border 1 -fuzz 3.5% -fill "$paper" -draw 'color 0,0 floodfill' -shave 1 \
    -strip -sampling-factor 4:4:4 -quality 88 "../../app/assets/wallpapers/$name.jpg"
  magick identify -format '%f %wx%h %b\n' "../../app/assets/wallpapers/$name.jpg"
done
