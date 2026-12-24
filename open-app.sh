#!/bin/bash
# Opens an app for 30 seconds and reports how it drew its window. Usage: open-app.sh <app> <path to .app>
# Then again with OpenGL forced, which is what a Mac without Metal gets.
# Not a test on macOS 10.13, and the machine may have no OpenGL: it reports, it does not block.
name="$1"; app="$2"
exe="$app/Contents/MacOS/$(basename "$app" .app)"
log="$(mktemp)"
upper="$(echo "$name" | tr '[:lower:]' '[:upper:]')"

try() {
  local label="$1" pid state; shift
  env RUST_LOG=info "$@" "$exe" >"$log" 2>&1 & pid=$!
  sleep 30
  if kill -0 "$pid" 2>/dev/null; then state="still open after 30 s"; kill "$pid"; else state="closed by itself"; fi
  wait "$pid" 2>/dev/null
  tail -40 "$log"
  echo "::notice::$name ($label) $state; $(grep -iE 'renderer|opengl|panick|error' "$log" | head -6 | cut -c1-300 | tr '\n' '|')"
}

try "its own choice"
try "OpenGL forced" "${upper}_RENDERER=opengl"
