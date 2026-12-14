#!/usr/bin/env bash
# Preview the candidates on Hyprpaper until Ctrl+C.
set -eu
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
# cd -- "$(dirname -- "${BASH_SOURCE[0]}")/candidates"
shopt -s nullglob nocaseglob
active=$(hyprctl hyprpaper listactive)
declare -A originals=()
while IFS= read -r line; do
  [[ $line == *": "* ]] || continue
  originals["${line%%:*}"]=${line#*: }
done <<<"$active"
if ((! ${#originals[@]})); then
  echo "No active Hyprpaper wallpapers found." >&2
  exit 1
fi

set_wallpaper() {
  hyprctl hyprpaper wallpaper "$1,$2,cover" >/dev/null
}

restore() {
  for monitor in "${!originals[@]}"; do
    set_wallpaper "$monitor" "${originals[$monitor]}" || echo "Could not restore $monitor" >&2
  done
}

trap restore EXIT
trap 'exit 0' INT TERM HUP
echo 'Press Ctrl+C to stop and restore your wallpaper.'
while :; do
  shown=0
  for file in *.*; do
    case ${file,,} in
    *.jpg | *.jpeg | *.png | *.webp) ;;
    *) continue ;;
    esac
    [[ -f $file ]] || continue
    printf '%s\n' "$file"
    for monitor in "${!originals[@]}"; do
      set_wallpaper "$monitor" "$PWD/$file"
    done
    shown=1
    sleep 5
  done
  if ((! shown)); then
    echo 'No candidate images found.' >&2
    exit 1
  fi
done
