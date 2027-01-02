#!/bin/sh
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
# Usage: test-script.sh <bash | sh | zsh> <install.sh>
# The install script as a user runs it, then a new shell of that kind finds bonk at the published version.
set -eu
shell=$1
script=$2
if ! command -v curl > /dev/null || ! command -v gpg > /dev/null || ! command -v "$shell" > /dev/null; then
  if command -v apt-get > /dev/null; then
    apt-get update -q
    apt-get install -yq curl ca-certificates gnupg "$shell"
  elif command -v apk > /dev/null; then
    apk add --no-cache curl gnupg
  else
    brew install gnupg
  fi
fi
expected="bonk $(curl -fsSL https://packages.bonk-os.app/version.txt)"
SHELL=$(command -v "$shell") sh "$script"
case "$shell" in
  sh) actual=$(sh -lc 'bonk --version') ;;
  *) actual=$("$shell" -ic 'bonk --version' 2> /dev/null) ;;
esac
[ "$actual" = "$expected" ] || { echo "ERROR: \"$actual\" instead of \"$expected\"" >&2; exit 1; }
echo "OK $actual, found by a new $shell"
