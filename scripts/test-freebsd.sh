#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
set -euo pipefail

if [ $# -ne 3 ]; then
  echo "usage: PKG=<pkg executable> test-freebsd.sh <site directory> <repository address> <public key>" >&2
  exit 2
fi
site=$1
address=$2
key=$3
pkg=${PKG:-pkg}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
openssl genrsa 2048 2> /dev/null | openssl rsa -pubout -out "$work/other.pub" 2> /dev/null

install_from() {
  local arch=$1 package=$2 pubkey=$3 root=$4
  mkdir -p "$root/repos" "$root/tree"
  printf 'bonk: { url: "%s/freebsd/%s", signature_type: "pubkey", pubkey: "%s", enabled: yes }\n' \
    "$address" "$arch" "$pubkey" > "$root/repos/bonk.conf"
  "$pkg" -o ABI="FreeBSD:14:$arch" -o OSVERSION=1400000 -o ASSUME_ALWAYS_YES=yes \
    -o REPOS_DIR="$root/repos" -o PKG_DBDIR="$root/db" -o PKG_CACHEDIR="$root/cache" \
    -r "$root/tree" install "$package"
}

for folder in "$site"/freebsd/*/; do
  [ -d "$folder" ] || continue
  arch=$(basename "$folder")
  for package in $(for file in "$folder"bonk*.pkg; do "$pkg" query -F "$file" '%n'; done | sort -u); do
    if install_from "$arch" "$package" "$work/other.pub" "$work/refused-$arch-$package" > "$work/refused.log" 2>&1; then
      echo "ERROR: $package for $arch installs under a key that did not sign the repository" >&2
      exit 1
    fi
    install_from "$arch" "$package" "$key" "$work/$arch-$package" > "$work/install.log" 2>&1 \
      || { cat "$work/install.log" >&2; echo "ERROR: $package for $arch does not install" >&2; exit 1; }
    LC_ALL=C readelf -n "$work/$arch-$package/tree/usr/local/bin/bonk" | grep -q '^ *FreeBSD .*NT_VERSION' \
      || { echo "ERROR: $package for $arch installs no FreeBSD bonk" >&2; exit 1; }
    echo "OK $package for $arch"
  done
done
