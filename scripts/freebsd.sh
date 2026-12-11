#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 3 ]; then
  echo "usage: PKG=<pkg executable> freebsd.sh <directory of releases> <site directory> <RSA signing key>" >&2
  exit 2
fi
input=$1
site=$2
key=$3
pkg=${PKG:-pkg}

while IFS= read -r package; do
  abi=$("$pkg" query -F "$package" '%q')
  folder="$site/freebsd/${abi##*:}"
  mkdir -p "$folder"
  cp "$package" "$folder/"
done < <(find "$input" -name 'bonk*-freebsd-*.pkg')

for repo in "$site"/freebsd/*/; do
  [ -d "$repo" ] || continue
  "$pkg" repo -q "$repo" "rsa:$key"
done
