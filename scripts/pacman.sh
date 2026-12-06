#!/usr/bin/env bash
# Usage: pacman.sh <directory of releases> <site directory>
set -euo pipefail

repo="$2/arch/x86_64"
mkdir -p "$repo"
find "$1" -name '*.pkg.tar.zst' -exec cp -t "$repo" {} +
compgen -G "$repo/*.pkg.tar.zst" > /dev/null || exit 0
# repo-add keeps the last package added for a name: oldest first, so 0.1.10 is not replaced by 0.1.9.
mapfile -t packages < <(cd "$repo" && printf '%s\n' ./*.pkg.tar.zst | sort -V)
docker run --rm --volume "$repo:/repo" archlinux:latest sh -ec \
  'cd /repo && repo-add --quiet bonk.db.tar.gz "$@" && chown -R '"$(id -u):$(id -g)"' /repo' sh "${packages[@]}"
cd "$repo"
# Pages does not serve symlinks: real files.
rm -f bonk.db bonk.files
cp bonk.db.tar.gz bonk.db
cp bonk.files.tar.gz bonk.files
for f in *.pkg.tar.zst bonk.db bonk.files; do
  gpg --batch --yes --local-user "$GPG_KEY_ID" --detach-sign -o "$f.sig" "$f"
done
