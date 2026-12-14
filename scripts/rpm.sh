#!/usr/bin/env bash
# Usage: rpm.sh <directory of releases> <site directory>
set -euo pipefail

mapfile -t arches < <(find "$1" -name '*.rpm' | sed 's/.*\.\([^.]*\)\.rpm$/\1/' | sort -u)
for arch in "${arches[@]}"; do
  repo="$2/rpm/$(sed 's/^i[3-6]86$/i386/' <<< "$arch")"
  mkdir -p "$repo"
  find "$1" -name "*.$arch.rpm" -exec cp -t "$repo" {} +
  rpmsign --define "_gpg_name $GPG_KEY_ID" --define "__gpg /usr/bin/gpg" --addsign "$repo"/*.rpm
  createrepo_c --quiet "$repo"
  gpg --batch --yes --local-user "$GPG_KEY_ID" --armor --detach-sign \
    -o "$repo/repodata/repomd.xml.asc" "$repo/repodata/repomd.xml"
done
cat > "$2/rpm/bonk.repo" <<'REPO'
[bonk]
name=Bonk
baseurl=https://packages.bonk-os.app/rpm/$basearch
enabled=1
priority=90
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://packages.bonk-os.app/bonk.asc
REPO
