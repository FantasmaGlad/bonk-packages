#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
# Usage: rpm.sh <directory of releases> <site directory>
set -euo pipefail

SCRIPTS=$(dirname "$0")
REPOS="$2/rpm"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

extract_newest() {
  local package tree
  while IFS= read -r package; do
    tree="$work/trees/$(basename "$(dirname "$package")")/$(rpm --query --queryformat '%{NAME}' --package "$package")"
    [ ! -d "$tree" ] || continue
    mkdir -p "$tree"
    rpm2archive --nocompression - < "$package" | tar -x -C "$tree"
  done < <(find "$REPOS" -name '*.rpm' | sort -rV)
}

write_metadata() {
  local catalog=$1 folder=$2 icons
  mkdir -p "$folder"
  cp "$catalog" "$folder/appstream.xml"
  cp "$catalog" "$folder/appdata.xml"
  for icons in "$work"/catalog/icons-*.tar; do
    cp "$icons" "$folder/appstream-$(basename "$icons")"
  done
  cp "$work/catalog/icons.tar" "$folder/appdata-icons.tar"
  cp "$work/catalog/icons.tar" "$folder/appstream-icons.64x64.tar"
  tar --concatenate --file="$folder/appstream-icons.64x64.tar" "$work/catalog/icons-64x64.tar"
}

mkdir -p "$REPOS"
mapfile -t arches < <(find "$1" -name '*.rpm' | sed 's/.*\.\([^.]*\)\.rpm$/\1/' | sort -u)
for arch in "${arches[@]}"; do
  folder=$arch
  case $arch in i[3-6]86) folder=i386 ;; esac
  repo="$REPOS/$folder"
  mkdir -p "$repo"
  find "$1" -name "*.$arch.rpm" -exec cp -t "$repo" {} +
done
extract_newest
python3 "$SCRIPTS/appstream.py" "$work/trees" "$work/catalog" "$2"
for catalog in "$work"/catalog/*.xml; do
  [ -f "$catalog" ] || continue
  write_metadata "$catalog" "$REPOS/$(basename "$catalog" .xml)/appstream"
done
cat > "$REPOS/bonk.repo" <<'REPO'
[bonk]
name=Bonk
baseurl=https://packages.bonk-os.app/rpm/$basearch
enabled=1
priority=90
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://packages.bonk-os.app/bonk.asc
REPO
