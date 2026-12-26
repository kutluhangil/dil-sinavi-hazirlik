#!/bin/sh
# Makes the Google Play icon from the app icon and the feature graphic from play-kapak.html.
# Usage: CHROME=<chrome or chrome-headless-shell> store/play-gorsel.sh   (needs ImageMagick)
set -eu
cd "$(dirname "$0")"
magick ../app/ios/Runner/Assets.xcassets/AppIcon.appiconset/AppIcon.png -resize 512x512 -alpha off PNG24:play-icon-512.png
"${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}" --headless --disable-gpu --hide-scrollbars --allow-file-access-from-files \
  --user-data-dir="$(mktemp -d)" --window-size=1024,500 --screenshot="$PWD/play-feature-1024x500.png" "file://$PWD/play-kapak.html" 2>/dev/null
magick play-feature-1024x500.png -alpha off PNG24:play-feature-1024x500.png # Play refuses transparency.
