#!/usr/bin/env bash
# Usage: prepare.sh <app> <folder>
# Downloads the official source of <app> at the commit in apps.json and applies its High Sierra patch.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
app="$1" dir="$2"
rev="$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))[sys.argv[2]]["commit"])' "$here/apps.json" "$app")"
git init -q "$dir"
git -C "$dir" fetch -q --depth 1 "https://github.com/storytold/$app.git" "$rev"
git -C "$dir" checkout -q FETCH_HEAD
git -C "$dir" apply --whitespace=nowarn "$here/patches/$app.patch"
echo "$app $rev: High Sierra patch applied"
