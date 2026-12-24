#!/bin/sh
# Makes the adaptive Android launcher icons (108 dp layers, 72 dp visible) from the iOS icons.
# Without them Android 8 and later draws the square icon inside a white circle.
set -eu
cd "$(dirname "$0")/.."
res=android/app/src/main/res
mkdir -p "$res/drawable-xxxhdpi" "$res/mipmap-anydpi-v26"
for n in 1 2 3 4 5 6 7 8 9 10; do
  if [ "$n" = 1 ]; then set=AppIcon; name=ic_launcher; else set=AppIconV$n; name=ic_launcher_v$n; fi
  # The icon fills the visible part; its edge colors run on under the mask.
  magick "ios/Runner/Assets.xcassets/$set.appiconset/AppIcon.png" -resize 290x290 \
    -virtual-pixel edge -set option:distort:viewport 432x432-71-71 -distort SRT 0 +repage \
    -strip -quality 92 "$res/drawable-xxxhdpi/${name}_layer.webp"
  cat > "$res/mipmap-anydpi-v26/$name.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/${name}_layer"/>
    <foreground android:drawable="@android:color/transparent"/>
    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>
</adaptive-icon>
XML
done
