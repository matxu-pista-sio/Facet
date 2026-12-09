#!/usr/bin/env bash
# Re-render the README screenshots in docs/images/<design>/ from the gallery.
#
#   tools/update-screenshots.sh [build-dir] [blueprint|ant|all]
#
# Rendering is headless (QQuickRenderControl + OpenGL, no window is shown) but
# needs a GPU-capable session: run it from a desktop session or under Xvfb.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
build="${1:-$root/build/default}"
which="${2:-all}"
gallery="$build/examples/gallery/facet-gallery"

shot() { # design page theme size
    local design=$1 page=$2 theme=$3 size=$4
    local out="$root/docs/images/$design"
    mkdir -p "$out"
    local file="$out/$(echo "$page" | tr '[:upper:]' '[:lower:]')-$theme.png"
    "$gallery" --design "$design" --page "$page" --theme "$theme" --size "$size" --grab "$file"
    echo "wrote ${file#$root/}"
}

if [[ $which == all || $which == blueprint ]]; then
    for theme in light dark; do
        for page in Buttons Inputs Select Dates Selection Overlays Navigation Components Groups Data; do
            shot blueprint $page $theme 1200x900
        done
        shot blueprint Icons $theme 1200x700
    done
fi

if [[ $which == all || $which == ant ]]; then
    for theme in light dark; do
        for page in Buttons Inputs Select Dates Color Selection Navigation Display Feedback Data; do
            shot ant $page $theme 1200x900
        done
        shot ant Overlays $theme 1200x1000   # tall enough for the pinned popovers
        shot ant Theme $theme 1280x900      # wide enough for the three seed cards
        shot ant Icons $theme 1200x700
    done
fi
