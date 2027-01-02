#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: PKG=<pkg executable> freebsd.sh <directory of releases> <site directory>" >&2
  exit 2
fi
input=$1
site=$2
pkg=${PKG:-pkg}
mkdir -p "$site/freebsd"

while IFS= read -r package; do
  abi=$("$pkg" query -F "$package" '%q')
  folder="$site/freebsd/${abi##*:}"
  mkdir -p "$folder"
  cp "$package" "$folder/"
done < <(find "$input" -name 'bonk*-freebsd-*.pkg')
