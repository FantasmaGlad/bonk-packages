#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
set -euo pipefail

scripts=$(cd "$(dirname "$0")" && pwd)
icon="$scripts/../docs/icons/bonk.png"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fail() {
  echo "ERROR: $1" >&2
  cat "$work"/*.log >&2
  exit 1
}

application() {
  local root=$1 description=$2
  install -Dm 644 "$icon" "$root/usr/share/icons/hicolor/128x128/apps/bonk.png"
  mkdir -p "$root/usr/share/applications" "$root/usr/share/metainfo"
  printf '%s\n' '[Desktop Entry]' Type=Application Name=Bonk Exec=bonk Icon=bonk 'Categories=Utility;' \
    > "$root/usr/share/applications/bonk.desktop"
  cat > "$root/usr/share/metainfo/app.bonk_os.bonk.metainfo.xml" <<METAINFO
<?xml version="1.0" encoding="UTF-8"?>
<component type="desktop-application">
  <id>app.bonk_os.bonk</id>
  <metadata_license>CC0-1.0</metadata_license>
  <name>Bonk</name>
  <summary>Write bootable images</summary>
  <description>$description</description>
  <launchable type="desktop-id">bonk.desktop</launchable>
  <url type="homepage">https://bonk-os.app</url>
  <screenshots>
    <screenshot type="default"><image>https://bonk-os.app/screenshots/test.png</image></screenshot>
  </screenshots>
  <content_rating type="oars-1.1"/>
</component>
METAINFO
  touch -d @1700000000 "$root/usr/share/metainfo/app.bonk_os.bonk.metainfo.xml"
}

package_deb() {
  local root=$1 name=$2 version=$3
  mkdir -p "$work/releases"
  cp -a "$root" "$work/deb"
  mkdir -p "$work/deb/DEBIAN"
  printf '%s\n' "Package: $name" "Version: $version" 'Architecture: amd64' 'Maintainer: Test <test@invalid>' \
    'Description: test' > "$work/deb/DEBIAN/control"
  dpkg-deb --root-owner-group --build "$work/deb" "$work/releases/${name}_${version}_amd64.deb" > /dev/null
  rm -rf "$work/deb"
}

package_rpm() {
  local root=$1 name=$2 version=$3
  printf '%s\n' '%define __os_install_post %{nil}' "Name: $name" "Version: $version" 'Release: 1' 'Summary: test' \
    'License: test' 'AutoReqProv: no' '%description' 'test' '%install' "cp -a $root/. %{buildroot}/" '%files' \
    '/usr' > "$work/test.spec"
  rpmbuild --quiet -bb --target x86_64-linux --define "_topdir $work/rpmbuild" --define "_rpmdir $work/releases" \
    --define '_rpmfilename %%{NAME}-%%{VERSION}-%%{RELEASE}.%%{ARCH}.rpm' "$work/test.spec" \
    > "$work/rpmbuild.log" 2>&1 || fail "the test package is not built"
}

package() {
  package_deb "$@"
  package_rpm "$@"
}

build() {
  local manager
  rm -rf "$1"
  for manager in apt rpm; do
    bash "$scripts/$manager.sh" "$work/releases" "$1" > "$work/$manager.log" 2>&1 || return 1
  done
}

expect_line() {
  grep -qF -- "$2" "$1" || fail "$1 has no \"$2\""
}

expect_icon() {
  tar -tf "$1" > "$work/icons.txt"
  grep -qxF "$2" "$work/icons.txt" || fail "$1 has no $2"
}

plain="$work/plain" listed="$work/listed" newer="$work/newer" invalid="$work/invalid"
mkdir -p "$plain/usr/share/doc"
application "$listed" '<p>Older text.</p>'
application "$newer" '<p>Newer text.</p>'
application "$invalid" '<p>Unclosed.'

package "$plain" bonk 0.1.9
package "$plain" bonk-cli 0.1.9
build "$work/site" || fail "packages without metainfo refused"
[ -z "$(find "$work/site" -name 'dep11' -o -name 'appstream' -o -name 'media')" ] || fail "a catalog without metainfo"
echo "OK no catalog without metainfo"

package "$listed" bonk 0.1.10
package "$newer" bonk 0.1.11
build "$work/site" || fail "a valid metainfo refused"
dep11="$work/site/debian/dists/stable/main/dep11"
components="$dep11/Components-amd64.yml"
appstream="$work/site/rpm/x86_64/appstream"
[ "$(grep -c '^ID:' "$components")" = 1 ] || fail "$components does not hold one application"
for line in 'Origin: bonk' 'Package: bonk' 'Newer text.' 'https://bonk-os.app/screenshots/test.png'; do
  expect_line "$components" "$line"
done
expect_line "$appstream/appstream.xml" '<pkgname>bonk</pkgname>'
expect_line "$appstream/appstream.xml" 'Newer text.'
for file in Components-amd64.yml.gz Components-amd64.yml.xz icons-64x64.tar.gz icons-128x128.tar.gz; do
  [ -f "$dep11/$file" ] || fail "$file missing"
  expect_line "$work/site/debian/dists/stable/Release" "main/dep11/$file"
done
expect_icon "$appstream/appstream-icons-64x64.tar" app.bonk_os.bonk.png
expect_icon "$appstream/appstream-icons.64x64.tar" app.bonk_os.bonk.png
expect_icon "$appstream/appstream-icons.64x64.tar" 64x64/app.bonk_os.bonk.png
expect_icon "$appstream/appdata-icons.tar" 64x64/app.bonk_os.bonk.png
remote=$(grep -o 'https://packages.bonk-os.app/media/.*/icons/128x128/.*' "$components") || fail "no icon address"
[ -f "$work/site/${remote#https://packages.bonk-os.app/}" ] || fail "$remote is not in the site"
echo "OK one application, from the newest package"

build "$work/again" || fail "a second construction refused"
diff -r "$dep11" "$work/again/debian/dists/stable/main/dep11" || fail "two DEP-11 catalogs differ"
diff -r "$appstream" "$work/again/rpm/x86_64/appstream" || fail "two RPM catalogs differ"
diff -r "$work/site/media" "$work/again/media" || fail "two icon folders differ"
echo "OK same catalog twice"

package "$invalid" bonk 0.1.12
if build "$work/site"; then
  fail "an invalid metainfo accepted"
fi
grep -q '^ERROR: appstreamcli compose refuses' "$work/apt.log" || fail "an invalid metainfo refused without its name"
echo "OK invalid metainfo refused"
