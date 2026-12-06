#!/usr/bin/env bash
# Usage: pacman.sh <directory of releases> <site directory>
set -euo pipefail

index_repository() {
  local repo=$1 packages
  # repo-add keeps the last package added for a name: oldest first, so 0.1.10 is not replaced by 0.1.9.
  mapfile -t packages < <(cd "$repo" && printf '%s\n' ./*.pkg.tar.zst | sort -V)
  docker run --rm --volume "$repo:/repo" archlinux:latest sh -ec \
    'cd /repo && repo-add --quiet bonk.db.tar.gz "$@" && chown -R '"$(id -u):$(id -g)"' /repo' sh "${packages[@]}"
  # Pages does not serve symlinks: real files.
  rm -f "$repo/bonk.db" "$repo/bonk.files"
  cp "$repo/bonk.db.tar.gz" "$repo/bonk.db"
  cp "$repo/bonk.files.tar.gz" "$repo/bonk.files"
  for f in "$repo"/*.pkg.tar.zst "$repo/bonk.db" "$repo/bonk.files"; do
    gpg --batch --yes --local-user "$GPG_KEY_ID" --detach-sign -o "$f.sig" "$f"
  done
}

# pacman reads the repository of its own architecture (arch/$arch), the last field of a package name.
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
