#!/usr/bin/env bash
# Re-render the README screenshots in docs/images from the gallery.
#
#   tools/update-screenshots.sh [build-dir]
#
# Rendering is headless (QQuickRenderControl + OpenGL, no window is shown) but
# needs a GPU-capable session: run it from a desktop session or under Xvfb.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
build="${1:-$root/build/default}"
gallery="$build/examples/gallery/facet-gallery"
out="$root/docs/images"
mkdir -p "$out"

shot() { # page theme size [extra args...]
    local page=$1 theme=$2 size=$3; shift 3
    local file="$out/$(echo "$page" | tr '[:upper:]' '[:lower:]')-$theme.png"
    "$gallery" --page "$page" --theme "$theme" --size "$size" --grab "$file" "$@"
    echo "wrote ${file#$root/}"
}

for theme in light dark; do
    shot Buttons    $theme 1200x900
    shot Inputs     $theme 1200x900
    shot Selection  $theme 1200x900
    shot Overlays   $theme 1200x900
    shot Navigation $theme 1200x900
    shot Components $theme 1200x900
    shot Groups     $theme 1200x900
    shot Data       $theme 1200x900
    shot Icons      $theme 1200x700
done
