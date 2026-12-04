#!/usr/bin/env bash
# Builds the web preview into web/pkg, and its service worker into web/sw.js.
# Serve web/ with any static server, e.g.
#   ./web/build.sh && python3 -m http.server -d web 8000
set -euo pipefail
cd "$(dirname "$0")/.."

cargo build --lib --target wasm32-unknown-unknown --no-default-features --features web \
  --profile release-web
wasm-bindgen --target web --no-typescript --out-dir web/pkg \
  target/wasm32-unknown-unknown/release-web/spod.wasm
if command -v wasm-opt >/dev/null; then
  wasm-opt -Os web/pkg/spod_bg.wasm -o web/pkg/spod_bg.wasm
fi

# The service worker caches what this build made, under a name from its
# contents, so an installed copy updates when, and only when, they change.
version=$(cat web/index.html web/manifest.webmanifest web/pkg/spod.js web/pkg/spod_bg.wasm web/icons/* \
  | sha256sum | cut -c1-12)
sed "s/__VERSION__/$version/" web/sw.in.js > web/sw.js
ls -lh web/pkg web/sw.js
