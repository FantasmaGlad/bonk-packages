#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
# Usage: pacman.sh <directory of releases> <site directory>
set -euo pipefail

index_repository() {
  local repo=$1 packages
  mapfile -t packages < <(cd "$repo" && printf '%s\n' ./*.pkg.tar.zst | sort -V)
  docker run --rm --volume "$repo:/repo" archlinux:latest sh -ec \
    'cd /repo && repo-add --quiet bonk.db.tar.gz "$@" && chown -R '"$(id -u):$(id -g)"' /repo' sh "${packages[@]}"
  rm -f "$repo/bonk.db" "$repo/bonk.files"
  cp "$repo/bonk.db.tar.gz" "$repo/bonk.db"
  cp "$repo/bonk.files.tar.gz" "$repo/bonk.files"
}

mkdir -p "$2/arch"
while IFS= read -r package; do
  name=${package##*/}
  name=${name%.pkg.tar.zst}
  mkdir -p "$2/arch/${name##*-}"
  cp "$package" "$2/arch/${name##*-}/"
done < <(find "$1" -name '*.pkg.tar.zst')

for repo in "$2"/arch/*/; do
  [ -d "$repo" ] || continue
  index_repository "$(realpath "$repo")"
done
