#!/bin/sh
# Installs the bloodpress binary from a GitHub release:
#   curl -fsSL https://raw.githubusercontent.com/vss-island/bloodpress/main/install.sh | sh
#
# BLOODPRESS_VERSION      the version to install, such as 0.1.1 (default: the latest release)
# BLOODPRESS_INSTALL_DIR  where to put the binary (default: ~/.local/bin)
set -eu

die() {
  printf 'bloodpress install: %s\n' "$*" >&2
  exit 1
}

fetch() {
  curl -fsSL --proto '=https' --tlsv1.2 --connect-timeout 30 --retry 3 -o "$2" "$1" || die "could not download $1"
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum < "$1" | cut -d ' ' -f 1
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 < "$1" | cut -d ' ' -f 1
  else
    die "needs sha256sum or shasum to verify the download"
  fi
}

# Everything runs from main, so a download of this script that is cut off does nothing.
main() {
  command -v curl >/dev/null 2>&1 || die "needs curl"

  platform=$(uname -sm)
  case "$platform" in
    "Darwin arm64") asset=bloodpress-macos-arm64.tar.gz ;;
    "Linux x86_64") asset=bloodpress-linux-x64.tar.gz ;;
    "Linux aarch64") asset=bloodpress-linux-arm64.tar.gz ;;
    *) die "there is no binary for $platform (only macOS arm64, Linux x86_64 and Linux arm64)" ;;
  esac

  releases=https://github.com/vss-island/bloodpress/releases
  version=${BLOODPRESS_VERSION:-}
  if [ -n "$version" ]; then
    from=$releases/download/v${version#v}
  else
    from=$releases/latest/download
  fi

  dir=${BLOODPRESS_INSTALL_DIR:-}
  if [ -z "$dir" ]; then
    [ -n "${HOME:-}" ] || die "set HOME or BLOODPRESS_INSTALL_DIR"
    dir=$HOME/.local/bin
  fi
  mkdir -p "$dir"
  dir=$(cd "$dir" && pwd)
  [ ! -d "$dir/bloodpress" ] || die "$dir/bloodpress is a folder"

  # Inside the install folder, so the last step is a rename that can't leave half a binary.
  tmp=$(mktemp -d "$dir/.bloodpress-install.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM

  fetch "$from/$asset" "$tmp/$asset"
  fetch "$from/SHA256SUMS" "$tmp/SHA256SUMS"
  expected=$(awk -v name="$asset" '$2 == name { print $1 }' "$tmp/SHA256SUMS")
  [ -n "$expected" ] || die "SHA256SUMS has no entry for $asset"
  actual=$(sha256 "$tmp/$asset")
  [ "$actual" = "$expected" ] || die "the checksum of $asset is wrong, so nothing was installed"

  tar -xzf "$tmp/$asset" -C "$tmp" bloodpress
  installed=$("$tmp/bloodpress" --version) || die "the binary does not run on this system"
  mv -f "$tmp/bloodpress" "$dir/bloodpress"
  printf 'Installed %s to %s\n' "$installed" "$dir/bloodpress"

  case ":${PATH:-}:" in
    *":$dir:"*) ;;
    *) printf 'Add it to your PATH:\n  export PATH="%s:$PATH"\n' "$dir" ;;
  esac
}

main
