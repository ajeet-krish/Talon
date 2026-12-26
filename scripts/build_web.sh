#!/usr/bin/env sh
set -eu

BLOOD_BIN="${BLOOD_BIN:-blood}"
if ! command -v "$BLOOD_BIN" >/dev/null 2>&1; then
  if [ -x "$HOME/.blood/bin/blood" ]; then
    BLOOD_BIN="$HOME/.blood/bin/blood"
  fi
fi

mkdir -p dist
"$BLOOD_BIN" build talon_web.main --target wasm32-unknown-unknown --emit cdylib --release -o dist/talon_web.wasm
cp web/index.html dist/index.html
touch dist/.nojekyll
ls -lh dist/
