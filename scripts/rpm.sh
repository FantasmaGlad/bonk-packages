#!/usr/bin/env bash
# Usage: rpm.sh <directory of releases> <site directory>
set -euo pipefail

mkdir -p "$2/rpm"
mapfile -t arches < <(find "$1" -name '*.rpm' | sed 's/.*\.\([^.]*\)\.rpm$/\1/' | sort -u)
for arch in "${arches[@]}"; do
  folder=$arch
  case $arch in i[3-6]86) folder=i386 ;; esac
  repo="$2/rpm/$folder"
  mkdir -p "$repo"
  find "$1" -name "*.$arch.rpm" -exec cp -t "$repo" {} +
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
