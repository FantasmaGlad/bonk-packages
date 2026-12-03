#!/bin/sh
set -eu
PUBLIC=https://packages.bonk-os.app
U=${BONK_REPO_URL:-$PUBLIC}
KEY_ID=${BONK_KEY_ID:-8DE680FFBE475B663E8B019A757866E34D67014B}
# The .repo file names the public address: point it at the tested tree.
local_repo() { sed "s#$PUBLIC#$U#g" "$1"; }
# The installed binary must be Bonk at the published version: another package of the same name may win.
check_version() {
  expected="bonk $(curl -fsSL "$U/version.txt")"
  actual=$(bonk --version)
  [ "$actual" = "$expected" ] || { echo "ERROR: \"$actual\" instead of \"$expected\""; exit 1; }
  echo "OK $actual"
}
case "${PREFIX:-}" in
  */com.termux/*) termux=true ;;
  *) termux=false ;;
esac
if [ "$termux" = true ]; then
  # Termux's apt reads keys and sources under its own prefix.
  mkdir -p "$PREFIX/etc/apt/trusted.gpg.d" "$PREFIX/etc/apt/sources.list.d"
  curl -fsSL "$U/bonk.asc" -o "$PREFIX/etc/apt/trusted.gpg.d/bonk.asc"
  echo "deb $U/termux stable main" > "$PREFIX/etc/apt/sources.list.d/bonk.list"
  apt-get update -q
  apt-get install -yq bonk
  switch_back() { :; }
elif command -v apt-get > /dev/null; then
  apt-get update -q
  apt-get install -yq curl ca-certificates
  install -d /etc/apt/keyrings
  curl -fsSL "$U/bonk.gpg" -o /etc/apt/keyrings/bonk.gpg
  echo "deb [signed-by=/etc/apt/keyrings/bonk.gpg] $U/debian stable main" > /etc/apt/sources.list.d/bonk.list
  apt-get update -q
  apt-get install -yq --no-install-recommends bonk
  check_version
  apt-get remove -yq bonk
  apt-get install -yq --no-install-recommends bonk-cli
  switch_back() { apt-get remove -yq bonk-cli && apt-get install -yq --no-install-recommends bonk; }
elif command -v zypper > /dev/null; then
  command -v curl > /dev/null || zypper --non-interactive install --no-recommends curl
  # The install page commands: the .repo file picks the processor's repository ($basearch).
  rpm --import "$U/bonk.asc"
  if [ "$U" = "$PUBLIC" ]; then
    zypper --non-interactive addrepo "$U/rpm/bonk.repo"
  else
    curl -fsSL "$U/rpm/bonk.repo" -o /tmp/bonk.repo && local_repo /tmp/bonk.repo > /tmp/bonk-local.repo
    zypper --non-interactive addrepo /tmp/bonk-local.repo
  fi
  zypper --non-interactive refresh
  zypper --non-interactive install --no-recommends bonk
  check_version
  zypper --non-interactive remove bonk
  zypper --non-interactive install --no-recommends bonk-cli
  switch_back() { zypper --non-interactive remove bonk-cli && zypper --non-interactive install --no-recommends bonk; }
elif command -v dnf > /dev/null; then
  curl -fsSL "$U/rpm/bonk.repo" -o /tmp/bonk.repo
  local_repo /tmp/bonk.repo > /etc/yum.repos.d/bonk.repo
  dnf install -y --setopt=install_weak_deps=False bonk
  check_version
  dnf remove -y bonk
  dnf install -y --setopt=install_weak_deps=False bonk-cli
  switch_back() { dnf remove -y bonk-cli && dnf install -y --setopt=install_weak_deps=False bonk; }
elif command -v pacman > /dev/null; then
  pacman-key --init
  curl -fsSL "$U/bonk.asc" -o /tmp/bonk.asc
  pacman-key --add /tmp/bonk.asc
  pacman-key --lsign-key "$KEY_ID"
  printf '\n[bonk]\nSigLevel = Required\nServer = %s/arch/$arch\n' "$U" >> /etc/pacman.conf
  pacman -Sy --noconfirm bonk
  check_version
  pacman -R --noconfirm bonk
  pacman -S --noconfirm bonk-cli
  switch_back() { pacman -R --noconfirm bonk-cli && pacman -S --noconfirm bonk; }
else
  echo "ERROR: no known package manager; the install script has its own test (test-script.sh)" >&2
  exit 1
fi
check_version
# The documented way back: remove bonk-cli, install bonk.
switch_back
check_version
