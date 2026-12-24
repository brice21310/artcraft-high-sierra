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

# System functions and constants the programs link by name and that are newer than 10.13, according to
# the headers of the SDK. A warning, not a refusal: most stop the app only when they are called.
work="$(mktemp -d)"
for name in "$@"; do nm -u -m "$dir/$name"; done | grep -v 'weak external' | sed -nE 's/.* external _([A-Za-z_][A-Za-z0-9_]*).*/\1/p' | sort -u >"$work/names"
{
  for h in Foundation/Foundation AppKit/AppKit Carbon/Carbon CoreServices/CoreServices CoreText/CoreText CoreGraphics/CoreGraphics \
    ColorSync/ColorSync CoreAudio/CoreAudio CoreAudio/AudioHardwareTapping AudioToolbox/AudioToolbox CoreMIDI/CoreMIDI CoreMedia/CoreMedia \
    CoreVideo/CoreVideo VideoToolbox/VideoToolbox Metal/Metal QuartzCore/QuartzCore OpenGL/OpenGL IOKit/IOKitLib IOSurface/IOSurface \
    Security/Security SystemConfiguration/SystemConfiguration objc/runtime objc/message copyfile dirent dlfcn fcntl math netdb poll \
    pthread signal spawn stdio stdlib string time unistd sys/attr sys/clonefile sys/event sys/mman sys/random sys/socket sys/stat \
    sys/sysctl sys/uio sys/wait sys/xattr mach/mach mach/mach_time; do
    echo "#if __has_include(<$h.h>)"; echo "#include <$h.h>"; echo "#endif"
  done
  n=0
  while read -r s; do n=$((n + 1)); echo "const void *use_$n(void) { return (const void *)&$s; }"; done <"$work/names"
} >"$work/uses.m"
xcrun clang -fsyntax-only -arch x86_64 -mmacosx-version-min=10.13 -ferror-limit=0 -Wunguarded-availability -Wunguarded-availability-new \
  "$work/uses.m" >"$work/out" 2>&1 || true
newer="$(sed -nE "s/.*'([^']+)' is only available on (macOS [0-9.]+) or newer.*/\1 (\2)/p" "$work/out" | sort -u | tr '\n' ' ')"
echo "checked $(wc -l <"$work/names") names; newer than 10.13: ${newer:-none}"
echo "::notice::system names newer than macOS 10.13: ${newer:-none} ($(wc -l <"$work/names" | tr -d ' ') checked)"
