#!/bin/sh
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
set -eu
ID=app.bonk_os.bonk
publisher="<developer"
wait_for() {
  tries=30
  until [ -e "$1" ] || [ "$tries" -eq 0 ]; do
    tries=$((tries - 1))
    sleep 1
  done
}
if [ ! -e "/usr/share/metainfo/$ID.metainfo.xml" ]; then
  echo "OK the installed package describes no application"
  exit 0
fi
if command -v apt-get > /dev/null; then
  apt-get remove -yq bonk
  apt-get install -yq --no-install-recommends appstream apt-config-icons
  apt-get update -q
  catalog=/var/lib/swcatalog
elif command -v zypper > /dev/null; then
  zypper --non-interactive remove bonk
  zypper --non-interactive install --repo repo-oss --no-recommends AppStream libzypp-plugin-appdata || true
  if ! rpm --query AppStream libzypp-plugin-appdata; then
    echo "::warning::the openSUSE repository does not give AppStream: listing not checked on openSUSE"
    exit 0
  fi
  zypper --non-interactive refresh --force bonk
  catalog=/var/cache/swcatalog
  publisher=
  wait_for "$catalog/icons/bonk/64x64/$ID.png"
elif command -v dnf > /dev/null; then
  dnf remove -y bonk
  dnf install -y --setopt=install_weak_deps=False appstream libdnf5-plugin-appstream
  dnf makecache --refresh --setopt=optional_metadata_types=appstream
  catalog=/var/cache/swcatalog
else
  echo "OK no application catalog for this package manager"
  exit 0
fi
appstreamcli refresh-cache --force
appstreamcli get "$ID"
listing=$(appstreamcli dump "$ID")
for expected in "<pkgname>bonk</pkgname>" "<release " "<screenshot" ${publisher:+"$publisher"}; do
  case $listing in
    *"$expected"*) ;;
    *) echo "ERROR: the listing has no $expected"; exit 1 ;;
  esac
done
icon="$catalog/icons/bonk/64x64/$ID.png"
[ -s "$icon" ] || { echo "ERROR: $icon missing"; exit 1; }
echo "OK $ID listed before installation, icon $icon"
