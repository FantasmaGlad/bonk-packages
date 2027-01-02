#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
# Usage: apt.sh <directory of releases> <site directory>
set -euo pipefail

SCRIPTS=$(dirname "$0")
REPO="$2/debian"
DEP11="$REPO/dists/stable/main/dep11"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

extract_newest() {
  local package tree
  while IFS= read -r package; do
    tree="$work/trees/$(dpkg-deb --field "$package" Architecture)/$(dpkg-deb --field "$package" Package)"
    [ ! -d "$tree" ] || continue
    mkdir -p "$tree"
    dpkg-deb --extract "$package" "$tree"
  done < <(find "$REPO/pool" -name '*.deb' | sort -rV)
}

write_dep11() {
  local file
  mkdir -p "$DEP11"
  for file in "$work"/catalog/*.xml; do
    appstreamcli convert "$file" "$DEP11/Components-$(basename "$file" .xml).yml"
  done
  cp "$work"/catalog/icons-*.tar "$DEP11/"
  gzip -9kn "$DEP11"/*
  xz -9k "$DEP11"/Components-*.yml
}

mkdir -p "$REPO/pool"
find "$1" -name '*.deb' -exec cp -t "$REPO/pool" {} +
extract_newest
python3 "$SCRIPTS/appstream.py" "$work/trees" "$work/catalog" "$2"
[ ! -d "$work/catalog" ] || write_dep11
bash "$SCRIPTS/apt-index.sh" "$REPO"
