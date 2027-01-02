#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
set -euo pipefail

check=$(cd "$(dirname "$0")" && pwd)/site-overlap.sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

trees() {
  rm -rf "$work/published" "$work/dist"
  mkdir -p "$work/published/rpm/x86_64" "$work/published/.well-known" "$work/dist"
  touch "$work/published/install.sh" "$work/published/rpm/x86_64/bonk.rpm" \
    "$work/published/.well-known/security.txt"
}

legitimate_site() {
  mkdir -p "$work/dist/fr"
  touch "$work/dist/index.html" "$work/dist/fr/index.html" "$work/dist/robots.txt" \
    "$work/dist/sitemap.xml" "$work/dist/site.css"
}

expect_pass() {
  if ! bash "$check" "$work/published" "$work/dist" 2> "$work/errors"; then
    echo "ERROR: $1 refused: $(cat "$work/errors")" >&2
    exit 1
  fi
  echo "OK $1 accepted"
}

expect_refusal() {
  local case=$1 name
  shift
  if bash "$check" "$work/published" "$work/dist" 2> "$work/errors"; then
    echo "ERROR: $case accepted" >&2
    exit 1
  fi
  for name in "$@"; do
    if ! grep -qF "ERROR: $work/dist brings $name, already in the published tree;" "$work/errors"; then
      echo "ERROR: $case refused without naming $name: $(cat "$work/errors")" >&2
      exit 1
    fi
  done
  echo "OK $case refused"
}

trees
legitimate_site
expect_pass "the site pages"

trees
mkdir -p "$work/dist/rpm/x86_64"
touch "$work/dist/rpm/x86_64/evil.rpm"
expect_refusal "a package under a repository folder" rpm

trees
echo replaced > "$work/dist/install.sh"
expect_refusal "a replaced install.sh" install.sh

trees
mkdir -p "$work/dist/.well-known"
touch "$work/dist/.well-known/other.txt"
expect_refusal "a hidden folder" .well-known

trees
ln -s "$work/elsewhere" "$work/dist/install.sh"
expect_refusal "a link" install.sh

trees
legitimate_site
mkdir -p "$work/dist/rpm/x86_64" "$work/dist/.well-known"
touch "$work/dist/rpm/x86_64/evil.rpm" "$work/dist/install.sh" "$work/dist/.well-known/other.txt"
expect_refusal "three entries among the site pages" rpm install.sh .well-known

trees
rm -rf "$work/dist"
if bash "$check" "$work/published" "$work/dist" 2> /dev/null; then
  echo "ERROR: a missing site build accepted" >&2
  exit 1
fi
echo "OK a missing site build refused"
