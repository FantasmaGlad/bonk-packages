#!/bin/sh
set -eu

REPO=FantasmaGlad/Bonk
RELEASE_KEY=9F67B75803CE75260FB0D8952F20472E7865EDF1
ISSUER=https://token.actions.githubusercontent.com
PACKAGES_KEY_SHA256=f01a702bbbd8557cda37bd4cffe40a4e88ce3fac0f926d8a9bbb16872949bcd1
PKG_KEY_SHA256=b89dbd59658bdd42cb3adb6e526527d0b32651e592966712dc12b9425582f792

fail() { echo "ERROR: $1" >&2; exit 1; }
warn() { echo "WARNING: $1" >&2; }

sha256() {
  if command -v sha256sum > /dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}


check_signature() {
  if ! command -v gpg > /dev/null; then
    warn "gpg is missing: the signature of SHA256SUMS by the Bonk release key $RELEASE_KEY was not checked."
    return
  fi
  if ! curl -fsSL "$base/SHA256SUMS.asc" -o "$work/SHA256SUMS.asc" \
    || ! curl -fsSL "$base/bonk-release-key.asc" -o "$work/key.asc"; then
    # A host that hides the signature would otherwise leave only a SHA-256 it serves itself.
    [ "${BONK_INSECURE:-}" = 1 ] \
      || fail "Bonk $version has no signature of SHA256SUMS. BONK_INSECURE=1 installs it without this check."
    warn "Bonk $version has no signature of SHA256SUMS: the signature was not checked."
    return
  fi
  mkdir -m 700 "$work/gnupg"
  gpg --homedir "$work/gnupg" --batch --import "$work/key.asc" > "$work/gpg.txt" 2>&1 || true
  gpg --homedir "$work/gnupg" --batch --status-fd 1 --verify "$work/SHA256SUMS.asc" "$work/SHA256SUMS" \
    >> "$work/gpg.txt" 2>&1 || true
  # VALIDSIG ends with the fingerprint of the primary key that made the signature.
  if ! grep -q "^\[GNUPG:\] VALIDSIG .* $RELEASE_KEY\$" "$work/gpg.txt"; then
    cat "$work/gpg.txt" >&2
    fail "SHA256SUMS of Bonk $version is not signed by the Bonk release key $RELEASE_KEY."
  fi
  echo "SHA256SUMS signed by the Bonk release key $RELEASE_KEY."
}

# Without a token the API allows 60 requests an hour per address, shared behind a NAT. Prints the HTTP status.
read_attestations() {
  url="https://api.github.com/repos/$REPO/attestations/sha256:$(sha256 "$1")"
  if [ -n "${GITHUB_TOKEN:-}" ]; then
    curl -sSL -H "Authorization: Bearer $GITHUB_TOKEN" -w '%{http_code}' "$url" -o "$work/attestations.json"
  else
    curl -sSL -w '%{http_code}' "$url" -o "$work/attestations.json"
  fi
}

cosign_attestation() {
  # A called workflow signs under its own name: any workflow of the repository at the release tag is the signer.
  identity="^https://github\\.com/$REPO/\\.github/workflows/[^/@]+@refs/tags/v$(echo "$version" | sed 's/\./\\./g')\$"
  status=$(read_attestations "$1") || status=000
  case "$status" in
    200) ;;
    # GitHub holds no attestation for this content.
    404) return 1 ;;
    *) fail "the attestations of $archive could not be read from api.github.com (HTTP $status): try again later, set GITHUB_TOKEN, or sign in with gh auth login." ;;
  esac
  count=$(jq '.attestations | length' "$work/attestations.json")
  i=0
  while [ "$i" -lt "$count" ]; do
    jq ".attestations[$i].bundle" "$work/attestations.json" > "$work/bundle.json"
    if cosign verify-blob-attestation --bundle "$work/bundle.json" --new-bundle-format \
      --certificate-identity-regexp "$identity" --certificate-oidc-issuer "$ISSUER" \
      --type https://slsa.dev/provenance/v1 "$1" > /dev/null 2>&1; then
      return 0
    fi
    i=$((i + 1))
  done
  return 1
}

provenance_tool() {
  if command -v gh > /dev/null && gh auth status > /dev/null 2>&1; then
    echo gh
  elif command -v cosign > /dev/null && command -v jq > /dev/null; then
    echo cosign
  fi
}

# With neither check, only a SHA-256 served by the same host would vouch for the archive.
require_a_check() {
  if command -v gpg > /dev/null || [ -n "$(provenance_tool)" ] || [ "${BONK_INSECURE:-}" = 1 ]; then return; fi
  fail "nothing can authenticate Bonk $version: install gpg, gh (then gh auth login) or cosign with jq. BONK_INSECURE=1 installs it without these checks."
}

check_provenance() {
  tool=$(provenance_tool)
  if [ "$tool" = gh ]; then
    gh attestation verify "$1" --repo "$REPO" --signer-repo "$REPO" --source-ref "refs/tags/v$version" > /dev/null \
      || fail "$archive has no provenance attestation from the release workflow of Bonk $version."
  elif [ "$tool" = cosign ]; then
    cosign_attestation "$1" || fail "$archive has no provenance attestation from the release workflow of Bonk $version."
  else
    warn "neither gh signed in (gh auth login) nor cosign with jq is installed: the provenance of $archive was not checked, only its SHA-256. By hand: gh attestation verify $archive --repo $REPO"
    return
  fi
  echo "$archive built by the release workflow of $REPO at v$version."
}

# Termux: Bonk's package repository, so that pkg upgrade keeps it current.
install_termux() {
  mkdir -p "$PREFIX/etc/apt/trusted.gpg.d" "$PREFIX/etc/apt/sources.list.d"
  curl -fsSL https://packages.bonk-os.app/bonk.asc -o "$work/bonk.asc"
  [ "$(sha256 "$work/bonk.asc")" = "$PACKAGES_KEY_SHA256" ] || fail "bonk.asc is not the Bonk packages key."
  install -m 644 "$work/bonk.asc" "$PREFIX/etc/apt/trusted.gpg.d/bonk.asc"
  echo "deb https://packages.bonk-os.app/termux stable main" > "$PREFIX/etc/apt/sources.list.d/bonk.list"
  pkg install -y bonk
  bonk --version
  echo "Drives are reached through termux-usb (Termux:API). List them, then run Bonk with the path given:"
  echo "  termux-usb -l"
  echo "  termux-usb -r -E -e 'bonk list' /dev/bus/usb/001/002"
}

install_freebsd() {
  [ "$(id -u)" -eq 0 ] || fail "pkg installs Bonk for the whole system: run this script as root."
  site=https://packages.bonk-os.app
  repository="$site/freebsd/$(uname -p)"
  fetch -q -o "$work/meta.conf" "$repository/meta.conf" 2> /dev/null \
    || fail "Bonk has no FreeBSD build for $(uname -p)."
  fetch -q -o "$work/bonk-pkg.pub" "$site/bonk-pkg.pub"
  [ "$(sha256 "$work/bonk-pkg.pub")" = "$PKG_KEY_SHA256" ] || fail "bonk-pkg.pub is not the Bonk packages key."
  pkg -N > /dev/null 2>&1 || ASSUME_ALWAYS_YES=yes pkg bootstrap
  mkdir -p /usr/local/etc/pkg/keys /usr/local/etc/pkg/repos
  install -m 644 "$work/bonk-pkg.pub" /usr/local/etc/pkg/keys/bonk.pub
  cat > /usr/local/etc/pkg/repos/bonk.conf <<EOF
bonk: {
  url: "$repository",
  signature_type: "pubkey",
  pubkey: "/usr/local/etc/pkg/keys/bonk.pub",
  enabled: yes
}
EOF
  pkg install -y bonk
  bonk --version
}

# The release decides which processors have a build: SHA256SUMS lists them.
target_of() {
  machine=$(uname -m)
  case "$machine" in
    arm64) machine=aarch64 ;;
    i?86) machine=i686 ;;
  esac
  case "$system" in
    Linux) echo "linux-$machine" ;;
    Darwin) echo "macos-$machine" ;;
    *) fail "unsupported system: $system $machine" ;;
  esac
}

# version.txt is not signed: it could name an old release, genuine and signed, to bring a fixed flaw back.
refuse_older_release() {
  [ -x "$INSTALL_DIR/bonk" ] || return 0
  installed=$("$INSTALL_DIR/bonk" --version 2> /dev/null | awk '{ print $2 }') || return 0
  if echo "$version $installed" | awk '{ split($1, new, /[.-]/); split($2, old, /[.-]/)
    for (i = 1; i <= 3; i++) if (new[i] + 0 != old[i] + 0) exit !(new[i] + 0 < old[i] + 0); exit 1 }'; then
    fail "Bonk $version is older than the installed Bonk $installed: remove $INSTALL_DIR/bonk to install it."
  fi
}

clean_up() {
  if [ -d "$work/gnupg" ]; then gpgconf --homedir "$work/gnupg" --kill all 2> /dev/null || true; fi
  rm -rf "$work"
}

install_archive() {
  curl -fsSL "$base/SHA256SUMS" -o "$work/SHA256SUMS"
  check_signature
  archive="bonk-cli-$version-$target.tar.gz"
  expected=$(awk -v name="$archive" '$2 == name || $2 == "*" name { print $1 }' "$work/SHA256SUMS")
  [ -n "$expected" ] || fail "Bonk $version has no build for $target."
  curl -fsSL "$base/$archive" -o "$work/$archive"
  [ "$(sha256 "$work/$archive")" = "$expected" ] || fail "$archive does not match its SHA-256 in SHA256SUMS."
  check_provenance "$work/$archive"
  tar -xzf "$work/$archive" -C "$work"
  mkdir -p "$INSTALL_DIR"
  install -m 755 "$work"/bonk-*/bonk "$INSTALL_DIR/bonk"
  "$INSTALL_DIR/bonk" --version
}

# macOS and many distributions leave ~/.local/bin out of a new terminal's PATH.
add_to_path() {
  case ":$PATH:" in
    *":$INSTALL_DIR:"*) return ;;
  esac
  case "${SHELL:-}" in
    */zsh) profile="$HOME/.zshrc" ;;
    */bash) if [ "$system" = Darwin ]; then profile="$HOME/.bash_profile"; else profile="$HOME/.bashrc"; fi ;;
    *) profile="$HOME/.profile" ;;
  esac
  line="export PATH=\"$INSTALL_DIR:\$PATH\""
  grep -qsxF "$line" "$profile" || printf '\n%s\n' "$line" >> "$profile"
  echo "$INSTALL_DIR is in PATH from $profile: open a new terminal, or run: $line"
}

work=$(mktemp -d)
trap clean_up EXIT
if [ -n "${TERMUX_VERSION:-}" ] || [ "$(uname -o 2>/dev/null)" = Android ]; then
  install_termux
  exit 0
fi
if [ "$(uname -s)" = FreeBSD ]; then
  install_freebsd
  exit 0
fi
system=$(uname -s)
INSTALL_DIR="${BONK_INSTALL_DIR:-$HOME/.local/bin}"
target=$(target_of)
version=$(curl -fsSL https://packages.bonk-os.app/version.txt)
case "$version" in
  "" | *[!0-9A-Za-z.-]*) fail "version.txt does not hold a version." ;;
esac
refuse_older_release
require_a_check
# The release files, through a counted redirect to GitHub.
base="${BONK_RELEASE_URL:-https://packages.bonk-os.app/dl/script/v$version}"
install_archive
add_to_path
