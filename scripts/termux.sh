#!/usr/bin/env bash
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
  root="$work/$name"
  mkdir -p "$root/DEBIAN" "$root/$PREFIX_DIR/bin" "$root/$PREFIX_DIR/share/doc/bonk"
  tar -xzf "$archive" -C "$work"
  install -m 755 "$work/$name/bonk" "$root/$PREFIX_DIR/bin/bonk"
  install -m 644 "$work/$name/LICENSE" "$root/$PREFIX_DIR/share/doc/bonk/copyright"
  rm -f "$work/$name/bonk" "$work/$name/LICENSE"
  cat > "$root/DEBIAN/control" <<CONTROL
Package: bonk
Version: $version
Architecture: $arch
Maintainer: FantasmaGlad <security@bonk-os.app>
Depends: termux-api
Homepage: https://bonk-os.app
Description: Bootable media writer for USB drives, command line
 Writes bootable images to a USB drive plugged into the phone, through termux-usb.
CONTROL
  dpkg-deb --root-owner-group -Zxz --build "$root" "$REPO/pool/bonk_${version}_$arch.deb" > /dev/null
done

(
  cd "$REPO"
  for arch in aarch64 x86_64; do
    mkdir -p "dists/stable/main/binary-$arch"
    dpkg-scanpackages --multiversion --arch "$arch" pool /dev/null > "dists/stable/main/binary-$arch/Packages"
    gzip -9kn "dists/stable/main/binary-$arch/Packages"
  done
  apt-ftparchive \
    -o APT::FTPArchive::Release::Origin=Bonk \
    -o APT::FTPArchive::Release::Label=Bonk \
    -o APT::FTPArchive::Release::Suite=stable \
    -o APT::FTPArchive::Release::Codename=stable \
    -o APT::FTPArchive::Release::Components=main \
    -o "APT::FTPArchive::Release::Architectures=aarch64 x86_64" \
    release dists/stable > "$work/Release"
  mv "$work/Release" dists/stable/Release
  if [ -n "${GPG_KEY_ID:-}" ]; then
    gpg --batch --yes --local-user "$GPG_KEY_ID" --clearsign -o dists/stable/InRelease dists/stable/Release
    gpg --batch --yes --local-user "$GPG_KEY_ID" --armor --detach-sign -o dists/stable/Release.gpg dists/stable/Release
  fi
)
