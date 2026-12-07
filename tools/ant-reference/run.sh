#!/bin/sh
# Rebuild the antd 6 reference pages, token dumps, computed-style probe and PNGs.
#   ANTD_DIR  dir whose node_modules has antd@6.7.2 react@19 react-dom@19 @ant-design/cssinjs@~2.1.2
#             (must be the SAME copy antd uses), @ant-design/colors, puppeteer-core, esbuild
#   OUT_DIR   where generated files go (gallery.html, states.html, *.json, *.png)
#   CHROME    Chrome binary (default /opt/google/chrome/chrome)
# usage: ANTD_DIR=... OUT_DIR=... sh run.sh [build|tokens|probe|shots|all]   (default all)
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
: "${ANTD_DIR:?set ANTD_DIR}" "${OUT_DIR:?set OUT_DIR}"
NM="$ANTD_DIR/node_modules"
mkdir -p "$OUT_DIR"
step=${1:-all}

if [ "$step" = build ] || [ "$step" = all ]; then
  "$NM/.bin/esbuild" "$HERE/src/build.jsx" --bundle --platform=node --format=cjs --packages=external \
    --jsx=automatic --outfile="$OUT_DIR/build.cjs" --log-level=warning
  NODE_ENV=production NODE_PATH="$NM" node "$OUT_DIR/build.cjs" "$OUT_DIR" "$NM/antd"
fi
if [ "$step" = tokens ] || [ "$step" = all ]; then
  NODE_ENV=production NODE_PATH="$NM" node "$HERE/tokens.cjs" "$OUT_DIR"
fi
if [ "$step" = probe ] || [ "$step" = all ]; then
  NODE_PATH="$NM" node "$HERE/probe.cjs" "$OUT_DIR" "$OUT_DIR/gallery.html" "$OUT_DIR/states.html"
fi
if [ "$step" = shots ] || [ "$step" = all ]; then
  NODE_PATH="$NM" node "$HERE/shot.cjs" "$OUT_DIR/gallery.html" light "$OUT_DIR/light.png"
  NODE_PATH="$NM" node "$HERE/shot.cjs" "$OUT_DIR/gallery.html" dark "$OUT_DIR/dark.png"
  NODE_PATH="$NM" node "$HERE/shot.cjs" "$OUT_DIR/states.html" light "$OUT_DIR/states-light.png"
  NODE_PATH="$NM" node "$HERE/shot.cjs" "$OUT_DIR/states.html" dark "$OUT_DIR/states-dark.png"
fi
