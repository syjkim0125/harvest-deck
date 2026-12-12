#!/bin/bash
# Run here with the transparent 36-cell import as the first argument.
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
node motion.cjs "$1" "$tmp/atlas.png"
magick compare -metric AE "$tmp/atlas.png" ../../../../game/art/veyra/pilot.png null:
for item in ref bake; do
  input="$1"
  if [ "$item" = bake ]; then input="$tmp/atlas.png"; fi
  magick "$input" -crop 192x272+0+0 +repage "$tmp/$item.png"
  magick "$tmp/$item.png" -background '#9fbfc0' -alpha remove "$tmp/$item-color.png"
  magick "$tmp/$item.png" -alpha extract -negate "$tmp/$item-shape.png"
  magick "$tmp/$item-color.png" -filter Lanczos -resize 72x102 "$tmp/$item-small.png"
  magick "$tmp/$item-color.png" -stroke '#10949b' -strokewidth 1 -fill none -draw 'line 96,20 96,251 line 43,251 149,251' -stroke '#b72153' -fill '#ffdb76' -draw 'circle 96,28 99,28 circle 105,105 108,105 circle 98,111 101,111 circle 70,118 73,118 circle 123,118 126,118 circle 62,147 65,147 circle 60,169 63,169 circle 98,165 101,165 circle 82,201 85,201 circle 79,222 82,222 circle 77,254 80,254 circle 122,245 125,245' "$tmp/$item-marks.png"
  magick "$tmp/$item-color.png" "$tmp/$item-shape.png" "$tmp/$item-marks.png" "$tmp/$item-small.png" -gravity center -background '#9fbfc0' +append "$tmp/$item-row.png"
done
magick "$tmp/ref-row.png" "$tmp/bake-row.png" -append comparison.png
magick "$tmp/atlas.png" -background '#273e50' -alpha remove -resize 50% motion.png
