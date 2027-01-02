#!/bin/sh
# SPDX-License-Identifier: MIT
# SPDX-FileCopyrightText: 2026 FantasmaGlad
# Usage: test-verification.sh <install.sh>
# Needs gpg and a provenance tool (gh signed in, or cosign with jq): the genuine release installs with both
# checks passed; a hidden signature, a substituted archive, a modified SHA256SUMS and an older release are refused.
set -eu
script=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
here=$(cd "$(dirname "$0")" && pwd)
version=$(curl -fsSL https://packages.bonk-os.app/version.txt)
release="https://github.com/FantasmaGlad/Bonk/releases/download/v$version"
mirror="https://gitlab.com/api/v4/projects/89566133/packages/generic/bonk/$version"
work=$(mktemp -d)
server=
insecure=
installed=
tools=$PATH
stop_server() {
  if [ -n "$server" ]; then
    kill "$server" 2> /dev/null || true
    wait "$server" 2> /dev/null || true
    server=
  fi
}
trap 'stop_server; rm -rf "$work"' EXIT

install_from() {
  overrides=$1
  shift
  stop_server
  python3 "$here/local-release.py" 8089 "$release" "$overrides" "$@" &
  server=$!
  tries=0
  until python3 -c 'import socket; socket.create_connection(("127.0.0.1", 8089), 1).close()' 2> /dev/null; do
    if ! kill -0 "$server" 2> /dev/null; then
      echo "ERROR: the local release server stopped" >&2
      exit 1
    fi
    tries=$((tries + 1))
    if [ "$tries" -ge 150 ]; then
      echo "ERROR: the local release server does not listen on port 8089" >&2
      exit 1
    fi
    sleep 0.2
  done
  home=$(mktemp -d "$work/home.XXXXXX")
  if [ -n "$installed" ]; then
    mkdir "$home/bin"
    printf '#!/bin/sh\necho "bonk %s"\n' "$installed" > "$home/bin/bonk"
    chmod +x "$home/bin/bonk"
  fi
  HOME=$home BONK_INSTALL_DIR=$home/bin BONK_RELEASE_URL=http://127.0.0.1:8089 BONK_INSECURE=$insecure SHELL=/bin/sh \
    PATH=$tools sh "$script" > "$work/output" 2>&1
}

assert_output() {
  if ! grep -qF "$1" "$work/output"; then
    cat "$work/output" >&2
    echo "ERROR: \"$1\" missing from the output of $2" >&2
    exit 1
  fi
}

mkdir "$work/genuine"
curl -fsSL "$release/SHA256SUMS" -o "$work/genuine/SHA256SUMS"
for f in SHA256SUMS.asc bonk-release-key.asc; do
  curl -fsSL "$release/$f" -o "$work/genuine/$f" 2> /dev/null || curl -fsSL "$mirror/$f" -o "$work/genuine/$f"
done

install_from "$work/genuine" || { cat "$work/output" >&2; echo "ERROR: the genuine release is refused" >&2; exit 1; }
assert_output "signed by the Bonk release key" "the genuine release"
assert_output "built by the release workflow" "the genuine release"
archive=$(sed -n 's/^\(bonk-cli-[^ ]*\.tar\.gz\) built by .*/\1/p' "$work/output")
echo "OK genuine release: signature and provenance of $archive checked"

mkdir "$work/archive"
curl -fsSL "$release/$archive" -o "$work/archive/$archive"
printf 'x' >> "$work/archive/$archive"
if command -v sha256sum > /dev/null; then sum="sha256sum"; else sum="shasum -a 256"; fi
(cd "$work/archive" && $sum "$archive") > "$work/archive/SHA256SUMS"
if install_from "$work/archive" SHA256SUMS.asc; then
  cat "$work/output" >&2
  echo "ERROR: release installed without its signature" >&2
  exit 1
fi
assert_output "has no signature of SHA256SUMS. BONK_INSECURE=1" "the hidden signature"
echo "OK hidden signature: refused"

insecure=1
if install_from "$work/archive" SHA256SUMS.asc; then
  cat "$work/output" >&2
  echo "ERROR: substituted archive installed" >&2
  exit 1
fi
insecure=
assert_output "has no provenance attestation" "the substituted archive"
echo "OK substituted archive, recomputed SHA256SUMS: refused"

mkdir "$work/sums"
cp "$work/genuine/SHA256SUMS.asc" "$work/genuine/bonk-release-key.asc" "$work/sums/"
awk 'NR == 1 { $0 = (substr($0, 1, 1) == "0" ? "1" : "0") substr($0, 2) } { print }' "$work/genuine/SHA256SUMS" \
  > "$work/sums/SHA256SUMS"
if install_from "$work/sums"; then
  cat "$work/output" >&2
  echo "ERROR: modified SHA256SUMS accepted" >&2
  exit 1
fi
assert_output "is not signed by the Bonk release key" "the modified SHA256SUMS"
echo "OK modified SHA256SUMS under a genuine signature: refused"

mkdir "$work/bare"
for tool in sh curl awk cut mktemp uname rm sha256sum shasum; do
  if command -v "$tool" > /dev/null; then ln -s "$(command -v "$tool")" "$work/bare/$tool"; fi
done
tools=$work/bare
if install_from "$work/genuine"; then
  cat "$work/output" >&2
  echo "ERROR: release installed with no tool to check it" >&2
  exit 1
fi
assert_output "nothing can authenticate Bonk" "the machine without gpg, gh or cosign"
echo "OK no gpg, gh or cosign: refused"
tools=$PATH

installed=99.0.0
if install_from "$work/genuine"; then
  cat "$work/output" >&2
  echo "ERROR: release older than the installed one accepted" >&2
  exit 1
fi
assert_output "is older than the installed Bonk 99.0.0" "the older release"
echo "OK release older than the installed one: refused"
