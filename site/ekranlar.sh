#!/bin/sh
# Draws the app screens on the site from the app itself. Usage: site/ekranlar.sh   (needs flutter)
set -eu
cd "$(dirname "$0")/../app"
OUT="$PWD/build/site-shots"
TO="../site/public/app-screens"
rm -rf "$OUT"
mkdir -p "$OUT"
SHOTS_DIR="$OUT" flutter test test/shots_test.dart --name 'pictures: ios(-dark)?$'
for pair in 03-bugun:bugun 04-ozet:ozet 06-profil:profil 08-kelime:kelime 13-kart:kart 14-arka:kart-arka 19-bosluk:sinav-sorusu 22-basarimlar:basarimlar 23-basarim-kutlama:basarim-kutlama 24-arkaplan:arkaplan; do
  cp "$OUT/ios-${pair%:*}.png" "$TO/${pair#*:}.png"
done
cp "$OUT/ios-dark-06-profil.png" "$TO/profil-dark.png"
