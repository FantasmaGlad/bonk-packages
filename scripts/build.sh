#!/usr/bin/env bash
set -euo pipefail

REPO=FantasmaGlad/Bonk
SITE=$PWD/site
INPUT=$PWD/input
rm -rf "$SITE" "$INPUT"
mkdir -p "$INPUT" "$SITE"
grep -q "^PACKAGES_KEY_SHA256=$(sha256sum public/bonk.asc | cut -d ' ' -f 1)\$" public/install.sh \
  || { echo "install.sh does not pin public/bonk.asc"; exit 1; }
grep -q "^PKG_KEY_SHA256=$(sha256sum public/bonk-pkg.pub | cut -d ' ' -f 1)\$" public/install.sh \
  || { echo "install.sh does not pin public/bonk-pkg.pub"; exit 1; }
cp -r public/. "$SITE/"
cp -r web/dist/. "$SITE/"

mapfile -t TAGS < <(gh release list --repo "$REPO" --limit 10 --exclude-drafts --exclude-pre-releases \
  --json tagName --jq '.[].tagName' | head -n 2)
[ "${#TAGS[@]}" -gt 0 ] || { echo "no published release"; exit 1; }
echo "${TAGS[0]#v}" > "$SITE/version.txt"
python3 scripts/links.py "${TAGS[0]}" "$SITE"

for tag in "${TAGS[@]}"; do
  folder="$INPUT/$tag"
  mkdir -p "$folder"
  gh release download "$tag" --repo "$REPO" --dir "$folder" \
    --pattern '*.deb' --pattern '*.rpm' --pattern '*.pkg.tar.zst' --pattern 'bonk-cli-*-android-*.tar.gz' \
    --pattern 'bonk*-freebsd-*.pkg' \
    --pattern SHA256SUMS
  (cd "$folder" && sha256sum --ignore-missing --check --quiet SHA256SUMS && mv SHA256SUMS "$INPUT/$tag.sums")
done

for repo in apt rpm pacman termux; do
  bash "scripts/$repo.sh" "$INPUT" "$SITE"
done
bash scripts/scoop.sh "$INPUT" "$SITE" "${TAGS[0]}"
bash scripts/freebsd.sh "$INPUT" "$SITE" "${PKG_SIGNING_KEY_FILE:?}"

touch "$SITE/.nojekyll"
echo packages.bonk-os.app > "$SITE/CNAME"
