#!/bin/bash
# Builds the images of the README (docs/assets/readme/) from scenes of the
# example app rendered by tool/readme_screenshots.dart. Run it from the root of
# the repository after the example changed. Needs ImageMagick 7 (`magick`).
#
# Where each image is used in README.md (absolute raw.githubusercontent.com
# URLs on `main`, so they also show on pub.dev):
#
# | Image                              | README section                         |
# |------------------------------------|----------------------------------------|
# | docs/assets/readme/hero.png        | under the title, links to the demo     |
# | docs/assets/readme/styles.png      | "Three styles built in, yours in one"  |
# | docs/assets/readme/tour/<name>.png | "Made for real apps" (the table)       |
set -euo pipefail

OUT=docs/assets/readme
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$OUT/tour"

(cd example && flutter test tool/readme_screenshots.dart --dart-define=SHOT_DIR="$TMP")

BG_LIGHT="#F9FAFB"
BORDER="#DEDEE2"

# rounded <in> <out> <width> <radius>: [in] resized to [width] with rounded
# corners and a hairline border.
rounded() {
  magick "$1" -resize "$3x" \
    \( +clone -alpha extract -fill black -colorize 100 -fill white \
    -draw "roundrectangle 0,0 %[fx:w-1],%[fx:h-1] $4,$4" \) \
    -alpha off -compose CopyOpacity -composite \
    \( +clone -alpha transparent -fill none -stroke "$BORDER" -strokewidth 2 \
    -draw "roundrectangle 1,1 %[fx:w-2],%[fx:h-2] $4,$4" \) \
    -compose Over -composite "$2"
}

# shadowed <in> <out>: [in] with a soft drop shadow.
shadowed() {
  magick "$1" \( +clone -background "#1A1340" -shadow 28x24+0+16 \) +swap \
    -background none -layers merge +repage "$2"
}

# hero.png: the playground on a desktop (light, the simple style) and a phone
# (dark, a builder of your own), each with a snacky on the screen.
rounded "$TMP/hero_desktop.png" "$TMP/hero_desktop_r.png" 1600 20
shadowed "$TMP/hero_desktop_r.png" "$TMP/hero_desktop_s.png"
rounded "$TMP/hero_phone.png" "$TMP/hero_phone_r.png" 430 44
shadowed "$TMP/hero_phone_r.png" "$TMP/hero_phone_s.png"
magick -size 2000x1140 gradient:"#EEE9FF"-"#FFFFFF" \
  "$TMP/hero_desktop_s.png" -geometry +20+20 -composite \
  "$TMP/hero_phone_s.png" -geometry +1480+110 -composite \
  -resize 1600x "$OUT/hero.png"

# styles.png: every built-in builder and one of your own, with every type.
magick "$TMP/styles.png" -fuzz 1% -trim +repage -bordercolor "$BG_LIGHT" \
  -border 40 -resize 1200x "$OUT/styles.png"

# tour/<name>.png: a section of the example, light on the left, dark on the
# right of a slanted line.
for name in playground demos queue responsive; do
  magick "$TMP/${name}_dark.png" \
    \( -size 1440x900 xc:black -fill white -draw "polygon 840,0 1440,0 1440,900 600,900" \) \
    -alpha off -compose CopyOpacity -composite "$TMP/${name}_dark_half.png"
  magick "$TMP/$name.png" "$TMP/${name}_dark_half.png" -compose Over -composite \
    "$TMP/${name}_split.png"
  rounded "$TMP/${name}_split.png" "$OUT/tour/$name.png" 960 16
done

ls -la "$OUT" "$OUT/tour"
