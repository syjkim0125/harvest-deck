#!/bin/bash
# Run in this directory with Node and ImageMagick.
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
node pilot.cjs "$tmp/atlas.png"
for f in before.png "$tmp/atlas.png"; do
  n=$(basename "$f" .png)-crop
  magick "$f" -crop 192x224+0+224 +repage "$tmp/$n.png"
  magick "$tmp/$n.png" -background '#a5c4bd' -alpha remove "$tmp/$n-c.png"
  magick "$tmp/$n.png" -alpha extract -negate "$tmp/$n-s.png"
  magick "$tmp/$n-c.png" -filter Lanczos -resize 72x84 "$tmp/$n-view.png"
  magick "$tmp/$n-c.png" -stroke '#06b9b8' -strokewidth 1 -fill none -draw 'line 96,16 96,200 line 56,196 144,196' -stroke '#ee2255' -fill '#ffdc72' -draw 'circle 96,18 99,18 circle 103,96 106,96 circle 98,101 101,101 circle 75,104 78,104 circle 118,105 121,105 circle 75,125 78,125 circle 77,148 80,148 circle 96,137 99,137 circle 86,159 89,159 circle 86,176 89,176 circle 86,200 89,200 circle 106,190 109,190' "$tmp/$n-m.png"
  magick "$tmp/$n-c.png" "$tmp/$n-s.png" "$tmp/$n-m.png" "$tmp/$n-view.png" -gravity center -background '#a5c4bd' +append "$tmp/$n-row.png"
done
magick "$tmp/before-crop-row.png" "$tmp/atlas-crop-row.png" -append comparison.png
magick compare -metric AE "$tmp/atlas.png" ../../../../game/art/veyra/pilot.png null:
