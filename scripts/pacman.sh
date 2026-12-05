#!/usr/bin/env bash
# Usage: pacman.sh <directory of releases> <site directory>
set -euo pipefail

repo="$2/arch/x86_64"
mkdir -p "$repo"
find "$1" -name '*.pkg.tar.zst' -exec cp -t "$repo" {} +
compgen -G "$repo/*.pkg.tar.zst" > /dev/null || exit 0
docker run --rm --volume "$repo:/repo" archlinux:latest sh -ec \
  'cd /repo && repo-add --quiet bonk.db.tar.gz ./*.pkg.tar.zst && chown -R '"$(id -u):$(id -g)"' /repo'
cd "$repo"
# Pages does not serve symlinks: real files.
rm -f bonk.db bonk.files
cp bonk.db.tar.gz bonk.db
cp bonk.files.tar.gz bonk.files
for f in *.pkg.tar.zst bonk.db bonk.files; do
  gpg --batch --yes --local-user "$GPG_KEY_ID" --detach-sign -o "$f.sig" "$f"
done
