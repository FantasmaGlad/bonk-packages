#!/usr/bin/env bash
# Usage: apt.sh <directory of releases> <site directory>
set -euo pipefail

mkdir -p "$2/debian/pool"
find "$1" -name '*.deb' -exec cp -t "$2/debian/pool" {} +
bash "$(dirname "$0")/apt-index.sh" "$2/debian" amd64 arm64 i386
