#!/usr/bin/env bash
set -eu

if pgrep -u "$UID" -x rofi >/dev/null; then
  pkill -u "$UID" -x rofi
  exit 0
fi

wall_dir="$HOME/Pictures/wallpapers"
cache="$HOME/.cache"
image=$(find "$wall_dir" -maxdepth 1 -type f -print0 | while IFS= read -r -d '' img; do
  [[ $img == *$'\n'* ]] && continue
  printf '%s\0icon\x1f%s\n' "$img" "$img"
done | rofi -dmenu -no-custom -i -theme "$HOME/.config/rofi/wallpapers.rasi") || exit 0
[[ -f "$image" ]] || exit 0

mkdir -p "$cache"
preview=$(mktemp "$cache/rofi-wall.XXXXXXXX.jpg")
trap 'rm -f -- "$preview"' EXIT
if ! magick "${image}[0]" -resize '960x540^' -gravity center -extent 960x540 -quality 80 "$preview"; then
  notify-send "Wallpaper" "Could not read the selected image."
  exit 1
fi
if ! matugen image -t scheme-smart "$image"; then
  notify-send "Wallpaper" "Matugen could not generate the palette."
  exit 1
fi
awww img "$image" --transition-type grow --transition-pos center --transition-duration 0.9
mv -f -- "$preview" "$cache/rofi_wall.jpg"
ln -sfn -- "$cache/rofi_wall.jpg" "$HOME/.config/rofi/.current_wallpaper"
ln -sfn -- "$image" "$cache/wallpaper"
printf '%s\n' "$image" > "$cache/current_wallpaper"
