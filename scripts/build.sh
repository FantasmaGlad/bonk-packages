#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
set -euo pipefail

REPO=FantasmaGlad/Bonk
SITE=$PWD/site
INPUT=$PWD/input
rm -rf "$SITE" "$INPUT"
mkdir -p "$INPUT" "$SITE"
grep -q "^PACKAGES_KEY_SHA256=$(sha256sum public/bonk.asc | cut -d ' ' -f 1)\$" public/install.sh \
  || { echo "ERROR: install.sh does not pin public/bonk.asc; nothing is published" >&2; exit 1; }
grep -q "^PKG_KEY_SHA256=$(sha256sum public/bonk-pkg.pub | cut -d ' ' -f 1)\$" public/install.sh \
  || { echo "ERROR: install.sh does not pin public/bonk-pkg.pub; nothing is published" >&2; exit 1; }
cp -R public/. "$SITE/"

mapfile -t TAGS < <(gh release list --repo "$REPO" --limit 10 --exclude-drafts --exclude-pre-releases \
  --json tagName --jq '.[].tagName' | head -n 2)
[ "${#TAGS[@]}" -gt 0 ] || { echo "ERROR: no published release; nothing is published" >&2; exit 1; }
echo "${TAGS[0]#v}" > "$SITE/version.txt"
python3 scripts/links.py "${TAGS[0]}" "$SITE"

for tag in "${TAGS[@]}"; do
  folder="$INPUT/$tag"
  mkdir -p "$folder"
  gh release download "$tag" --repo "$REPO" --dir "$folder" \
    --pattern '*.deb' --pattern '*.rpm' --pattern '*.pkg.tar.zst' --pattern 'bonk-cli-*-android-*.tar.gz' \
    --pattern 'bonk*-freebsd-*.pkg' --pattern 'bonk-*-android-arm64.apk' --pattern 'bonk-*-android-x86_64.apk' \
    --pattern SHA256SUMS
  (cd "$folder" && sha256sum --ignore-missing --check --quiet SHA256SUMS && mv SHA256SUMS "$INPUT/$tag.sums")
done

for repo in apt rpm pacman termux; do
  bash "scripts/$repo.sh" "$INPUT" "$SITE"
done
bash scripts/scoop.sh "$INPUT" "$SITE" "${TAGS[0]}"
bash scripts/freebsd.sh "$INPUT" "$SITE"

gh release list --repo "$REPO" --limit 10 --exclude-drafts --exclude-pre-releases --json tagName,publishedAt \
  | jq '{packages: {"app.bonkos.bonk": {versions: [.[] | (.publishedAt | fromdate * 1000) as $date | (.tagName | ltrimstr("v")) as $version
      | ("arm64", "x86_64") | {key: "\($version)-\(.)", value: {file: {name: "/bonk-\($version)-android-\(.).apk"}, added: $date}}]
      | from_entries}}}' > "$INPUT/added.json"
mkdir "$INPUT/listing"
gh api "repos/$REPO/tarball/main" \
  | tar -xz -C "$INPUT/listing" --strip-components=4 --wildcards '*/fastlane/metadata/android/*'
bash scripts/fdroid.sh "$INPUT" "$SITE"

touch "$SITE/.nojekyll"
echo packages.bonk-os.app > "$SITE/CNAME"

bash scripts/site-overlap.sh "$SITE" web/dist
cp -R web/dist/. "$SITE/"
