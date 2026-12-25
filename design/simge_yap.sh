#!/bin/sh
# Turns the row icons in design/simgeler (SVG, black, two tones) into the masks that RowIcon tints.
# Usage: design/simge_yap.sh   (needs rsvg-convert and ImageMagick)
set -eu
cd "$(dirname "$0")/simgeler"
TO=../../app/assets/menu
rm -f "$TO"/*.webp
for svg in *.svg; do
  rsvg-convert -w 88 -h 88 "$svg" | magick png:- -define webp:lossless=true "$TO/${svg%.svg}.webp"
done
ls "$TO" | wc -l
