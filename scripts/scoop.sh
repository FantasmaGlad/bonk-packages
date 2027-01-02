#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
# Usage: scoop.sh <directory of releases> <site directory> <tag>
set -euo pipefail

mkdir -p "$2/scoop"
gh release download "$3" --repo FantasmaGlad/Bonk --dir "$2/scoop" --pattern bonk.json || echo "Scoop manifest not attached yet"
python3 "$(dirname "$0")/scoop-cli.py" "$1/$3.sums" "${3#v}" > "$2/scoop/bonk-cli.json"
