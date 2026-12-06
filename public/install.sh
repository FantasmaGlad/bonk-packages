#!/bin/sh
set -eu

REPO=FantasmaGlad/Bonk
RELEASE_KEY=9F67B75803CE75260FB0D8952F20472E7865EDF1
ISSUER=https://token.actions.githubusercontent.com

fail() { echo "ERROR: $1" >&2; exit 1; }
warn() { echo "WARNING: $1" >&2; }

sha256() {
  if command -v sha256sum > /dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}

# Releases up to 0.1.7 carry the workflow name binaires.yml in their attestations.
release_workflow() {
  echo "$version" | awk -F. '{ print ($1 == 0 && ($2 < 1 || ($2 == 1 && $3 + 0 <= 7))) ? "binaires.yml" : "binaries.yml" }'
}

check_signature() {
  if ! command -v gpg > /dev/null; then
    warn "gpg is missing: the signature of SHA256SUMS by the Bonk release key $RELEASE_KEY was not checked."
    return
  fi
  if ! curl -fsSL "$base/SHA256SUMS.asc" -o "$work/SHA256SUMS.asc" \
    || ! curl -fsSL "$base/bonk-release-key.asc" -o "$work/key.asc"; then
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
  identity="https://github.com/$REPO/.github/workflows/$(release_workflow)@refs/tags/v$version"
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
      --certificate-identity "$identity" --certificate-oidc-issuer "$ISSUER" \
      --type https://slsa.dev/provenance/v1 "$1" > /dev/null 2>&1; then
      return 0
    fi
    i=$((i + 1))
  done
  return 1
}

check_provenance() {
  if command -v gh > /dev/null && gh auth status > /dev/null 2>&1; then
    gh attestation verify "$1" --repo "$REPO" --signer-workflow "$REPO/.github/workflows/$(release_workflow)" \
      --source-ref "refs/tags/v$version" > /dev/null \
      || fail "$archive has no provenance attestation from the release workflow of Bonk $version."
  elif command -v cosign > /dev/null && command -v jq > /dev/null; then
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
  curl -fsSL https://packages.bonk-os.app/bonk.asc -o "$PREFIX/etc/apt/trusted.gpg.d/bonk.asc"
  echo "deb https://packages.bonk-os.app/termux stable main" > "$PREFIX/etc/apt/sources.list.d/bonk.list"
  pkg install -y bonk
  bonk --version
  echo "Drives are reached through termux-usb (Termux:API). List them, then run Bonk with the path given:"
  echo "  termux-usb -l"
  echo "  termux-usb -r -E -e 'bonk list' /dev/bus/usb/001/002"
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
    *) echo "Unsupported system: $system $machine" >&2; exit 1 ;;
  esac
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

if [ -n "${TERMUX_VERSION:-}" ] || [ "$(uname -o 2>/dev/null)" = Android ]; then
  install_termux
  exit 0
fi
system=$(uname -s)
INSTALL_DIR="${BONK_INSTALL_DIR:-$HOME/.local/bin}"
target=$(target_of)
version=$(curl -fsSL https://packages.bonk-os.app/version.txt)
# The release files, through a counted redirect to GitHub.
base="${BONK_RELEASE_URL:-https://packages.bonk-os.app/dl/script/v$version}"
work=$(mktemp -d)
trap clean_up EXIT
install_archive
add_to_path
