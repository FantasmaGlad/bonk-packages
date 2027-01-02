#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: FDROID=<fdroid executable> fdroid.sh <directory of releases> <site directory>" >&2
  exit 2
fi
input=$1
site=$2
fdroid=${FDROID:-fdroid}
app=app.bonkos.bonk
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/repo" "$work/metadata/$app"

find "$input" -name 'bonk-*-android-*.apk' -exec cp -t "$work/repo" {} +
cp -R "$input/listing/." "$work/metadata/$app/"
cp "$input/listing/en-US/images/icon.png" "$work/icon.png"
cp "$input/added.json" "$work/repo/index-v2.json"

cat > "$work/metadata/$app.yml" <<METADATA
Categories:
  - System
License: MIT
AuthorName: FantasmaGlad
AuthorEmail: support@bonk-os.app
WebSite: https://bonk-os.app
SourceCode: https://github.com/FantasmaGlad/Bonk
IssueTracker: https://github.com/FantasmaGlad/Bonk/issues
Changelog: https://github.com/FantasmaGlad/Bonk/releases
AllowedAPKSigningKeys: 113ee472f26f1dc01ab3d7f1f82a16a0d01e2f434fea2790948a5888273c7234
METADATA
(
  umask 077
  cat > "$work/config.yml" <<CONFIG
repo_url: https://packages.bonk-os.app/fdroid/repo
repo_name: Bonk
repo_description: The Android application of Bonk, as signed by the project.
repo_icon: icon.png
repo_pubkey: $(openssl x509 -in "$site/bonk-fdroid.crt" -outform DER | od -An -v -tx1 | tr -d ' \n')
archive_older: 0
CONFIG
)

(cd "$work" && "$fdroid" update --nosign > "$work/update.log" 2>&1) || { cat "$work/update.log" >&2; exit 1; }

expected=$(find "$work/repo" -maxdepth 1 -name '*.apk' | wc -l)
listed=$(jq --arg app "$app" '.packages[$app].versions | length' "$work/repo/index-v2.json")
if [ "$expected" -eq 0 ] || [ "$listed" != "$expected" ]; then
  cat "$work/update.log" >&2
  echo "ERROR: $listed of $expected APKs in the F-Droid index; nothing is published" >&2
  exit 1
fi

mkdir -p "$site/fdroid/repo"
cp -R "$work/repo/$app" "$work/repo/icons" "$work"/repo/*.apk "$work"/repo/{entry,index-v1,index-v2}.json "$site/fdroid/repo/"
