#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
# Usage: termux.sh <directory of releases> <site directory>
set -euo pipefail
umask 022

INPUT=$1
SITE=$2
PREFIX_DIR=data/data/com.termux/files/usr
REPO="$SITE/termux"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir -p "$REPO/pool"
find "$INPUT" -name 'bonk-cli-*-android-*.tar.gz' -print0 | while IFS= read -r -d '' archive; do
  name=$(basename "$archive" .tar.gz)
  version=${name#bonk-cli-}
  version=${version%-android-*}
  arch=${name##*-android-}
  root="$work/packages/$name"
  unpacked="$work/unpacked/$name"
  mkdir -p "$work/unpacked" "$root/DEBIAN" "$root/$PREFIX_DIR/bin" "$root/$PREFIX_DIR/share/doc/bonk"
  tar -xzf "$archive" -C "$work/unpacked"
  install -m 755 "$unpacked/bonk" "$root/$PREFIX_DIR/bin/bonk"
  install -m 644 "$unpacked/LICENSE" "$root/$PREFIX_DIR/share/doc/bonk/copyright"
  if [ -f "$unpacked/THIRD-PARTY-NOTICES.txt" ]; then
    install -m 644 -t "$root/$PREFIX_DIR/share/doc/bonk" "$unpacked/THIRD-PARTY-NOTICES.txt"
  fi
  cat > "$root/DEBIAN/control" <<CONTROL
Package: bonk
Version: $version
Architecture: $arch
Maintainer: FantasmaGlad <security@bonk-os.app>
Depends: termux-api
Homepage: https://bonk-os.app
Description: Writes bootable images to USB drives and burns discs, command line only
 Writes bootable images to a USB drive plugged into the phone, and burns them to CD, DVD and BD
 in a USB optical drive, through termux-usb.
CONTROL
  dpkg-deb --root-owner-group -Zxz --build "$root" "$REPO/pool/bonk_${version}_$arch.deb" > /dev/null
done

bash "$(dirname "$0")/apt-index.sh" "$REPO"
