#!/usr/bin/env bash
# Usage: apt-index.sh <repository directory>
set -euo pipefail

cd "$1"
# One index per architecture the packages of the pool name.
mapfile -t arches < <(find pool -name '*.deb' -exec dpkg-deb --field {} Architecture \; | sort -u)
for arch in "${arches[@]}"; do
  mkdir -p "dists/stable/main/binary-$arch"
  dpkg-scanpackages --multiversion --arch "$arch" pool /dev/null > "dists/stable/main/binary-$arch/Packages"
  gzip -9kn "dists/stable/main/binary-$arch/Packages"
done
release=$(mktemp)
trap 'rm -f "$release"' EXIT
apt-ftparchive \
  -o APT::FTPArchive::Release::Origin=Bonk \
  -o APT::FTPArchive::Release::Label=Bonk \
  -o APT::FTPArchive::Release::Suite=stable \
  -o APT::FTPArchive::Release::Codename=stable \
  -o APT::FTPArchive::Release::Components=main \
  -o "APT::FTPArchive::Release::Architectures=${arches[*]}" \
  release dists/stable > "$release"
mv "$release" dists/stable/Release
gpg --batch --yes --local-user "$GPG_KEY_ID" --clearsign -o dists/stable/InRelease dists/stable/Release
gpg --batch --yes --local-user "$GPG_KEY_ID" --armor --detach-sign -o dists/stable/Release.gpg dists/stable/Release
