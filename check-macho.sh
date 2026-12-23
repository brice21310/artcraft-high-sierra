#!/usr/bin/env bash
# Usage: check-macho.sh <folder> <program>...
# Fails when a program asks for a macOS newer than 10.13, or links a framework 10.13 does not have
# (dyld would stop the app at launch).
set -euo pipefail
dir="$1"; shift
for name in "$@"; do
  bin="$dir/$name"
  # Below 10.14 the linker writes LC_VERSION_MIN_MACOSX ("version"), not LC_BUILD_VERSION ("minos").
  minos=$(otool -l "$bin" | awk '/LC_VERSION_MIN_MACOSX|LC_BUILD_VERSION/ {f=1} f && ($1=="version" || $1=="minos") {print $2; exit}')
  echo "$name: minimum macOS $minos"
  [[ "$minos" = 10.13 ]] || { echo "::error::$name needs macOS $minos"; exit 1; }
  otool -L "$bin"
  if otool -L "$bin" | grep -v 'weak)' | grep -E 'UniformTypeIdentifiers|ScreenCaptureKit|AppTrackingTransparency|CryptoKit|SwiftUI|Combine\.framework|libswift|MetalPerformanceShadersGraph|QuickLookThumbnailing|QuickLookUI|SoundAnalysis|AVFAudio|Network\.framework'; then
    echo "::error::$name links a framework that macOS 10.13 does not have"; exit 1
  fi
done
