#!/bin/sh
# Build the Racer WebAssembly surface and stage the browser host into web/dist.
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
export PATH="$HOME/.blood/bin:$PATH"

mkdir -p web/dist
blood build racer_web --emit cdylib --target wasm32-unknown-unknown -o web/dist/surface.wasm

ui_web="$(blood pkg info ui.web | sed -n 's/^  cached: //p')"
ui="$(blood pkg info ui | sed -n 's/^  cached: //p')"
if [ -z "$ui_web" ] || [ ! -d "$ui_web/js" ] || [ -z "$ui" ] || [ ! -f "$ui/linux/shaders.wgsl.inc" ]; then
  echo "Cannot find cached ui / ui.web package files (run blood pkg fetch)" >&2
  exit 1
fi

rm -f web/dist/*.js web/dist/ui.wgsl web/dist/index.html web/dist/app.js \
      web/dist/manifest.webmanifest web/dist/icon-192.png web/dist/icon-512.png
cp "$ui_web"/js/abi.js \
   "$ui_web"/js/trap.js \
   "$ui_web"/js/window.js \
   "$ui_web"/js/render.js \
   "$ui_web"/js/editor.js \
   web/dist/
# Local host patch: vsync scheduling, coalesced pointer moves, 1.5x DPR cap.
cp web/host.js web/dist/host.js
# Local shader patch: analytic projection for straight line strokes.
python3 web/patch_ui_wgsl.py "$ui"/linux/shaders.wgsl.inc web/dist/ui.wgsl
cp web/index.html web/app.js web/manifest.webmanifest web/icon-192.png web/icon-512.png web/dist/
chmod 644 web/dist/*

echo "Built $(pwd)/web/dist"
