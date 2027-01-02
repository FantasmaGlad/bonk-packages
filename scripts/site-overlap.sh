#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
set -euo pipefail
shopt -s dotglob nullglob

if [ $# -ne 2 ]; then
  echo "usage: site-overlap.sh <published tree> <site build>" >&2
  exit 2
fi
for tree in "$@"; do
  [ -d "$tree" ] || { echo "ERROR: $tree is not a directory; nothing is published" >&2; exit 1; }
done

shared=()
for entry in "$2"/*; do
  name=${entry##*/}
  if [ -e "$1/$name" ] || [ -L "$1/$name" ]; then
    shared+=("$name")
  fi
done

if [ "${#shared[@]}" -gt 0 ]; then
  for name in "${shared[@]}"; do
    echo "ERROR: $2 brings $name, already in the published tree; nothing is published" >&2
  done
  exit 1
fi
