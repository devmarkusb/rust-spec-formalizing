#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P)"
cd "$ROOT"
# shellcheck source=versions.env
source scripts/versions.env

if [[ "$(uname -s)" != Linux || "$(uname -m)" != x86_64 ]]; then
  echo "This pinned bootstrap currently supports x86_64 Linux only." >&2
  echo "See docs/RESOURCES.md for the upstream cross-platform installation guides." >&2
  exit 1
fi

for tool in curl git rustup cc unzip tar sha256sum; do
  command -v "$tool" >/dev/null 2>&1 || {
    echo "Missing prerequisite: $tool" >&2
    exit 1
  }
done

mkdir -p .tools/downloads .tools/cargo-home/bin .cache

tmp_paths=()
cleanup() {
  if ((${#tmp_paths[@]} > 0)); then
    rm -rf "${tmp_paths[@]}"
  fi
}
trap cleanup EXIT

# rustup's proxies expect to find themselves below CARGO_HOME. Link only the
# host executables; their downloads and settings remain project-local. Ignore
# our own proxies so running setup after sourcing env.sh cannot create self-links.
host_rustup=""
while IFS= read -r candidate; do
  case "$candidate" in
    "$ROOT"/.tools/*) ;;
    *)
      host_rustup="$candidate"
      break
      ;;
  esac
done < <(type -P -a rustup)
if [[ -z "$host_rustup" ]]; then
  echo "Could not locate the host rustup executable." >&2
  exit 1
fi
host_cargo_bin="$(dirname "$host_rustup")"
for tool in rustup cargo rustc rustdoc rustfmt cargo-fmt; do
  if [[ -x "$host_cargo_bin/$tool" ]]; then
    ln -sfn "$host_cargo_bin/$tool" ".tools/cargo-home/bin/$tool"
  fi
done

download() {
  local url=$1 output=$2 checksum=$3
  if [[ -f "$output" ]] && echo "$checksum  $output" | sha256sum -c - >/dev/null 2>&1; then
    echo "${output}: OK"
    return 0
  fi
  echo "Downloading $url"
  local tmp="${output}.tmp.$$"
  tmp_paths+=("$tmp")
  rm -f "$tmp" || return 1
  curl -fL --retry 3 --progress-bar "$url" -o "$tmp" || return 1
  echo "$checksum  $tmp" | sha256sum -c - || return 1
  mv -f "$tmp" "$output"
}

install_archive() {
  local url=$1 archive=$2 checksum=$3 dest=$4 check_bin=$5 mode=$6
  local stamp="${dest}/.sha256"
  if [[ -x "${dest}/${check_bin}" && -f "$stamp" ]] && [[ "$(<"$stamp")" == "$checksum" ]]; then
    echo "${dest}: OK"
    return 0
  fi
  download "$url" "$archive" "$checksum" || return 1
  local stage="${dest}.tmp.$$"
  tmp_paths+=("$stage")
  rm -rf "$stage" || return 1
  mkdir -p "$stage" || return 1
  case "$mode" in
    zip-junk) unzip -q -j "$archive" -d "$stage" || return 1 ;;
    tgz) tar -xzf "$archive" -C "$stage" || return 1 ;;
    *)
      echo "Unknown extraction mode: $mode" >&2
      return 1
      ;;
  esac
  if [[ ! -x "${stage}/${check_bin}" ]]; then
    echo "Expected executable ${check_bin} missing after extracting ${archive}" >&2
    return 1
  fi
  printf '%s\n' "$checksum" > "${stage}/.sha256" || return 1
  rm -rf "$dest" || return 1
  mv "$stage" "$dest"
}

install_archive \
  "https://github.com/verus-lang/verus/releases/download/release/${VERUS_VERSION}/verus-${VERUS_VERSION}-x86-linux.zip" \
  .tools/downloads/verus.zip "$VERUS_SHA256" .tools/verus verus zip-junk
install_archive \
  "https://github.com/pereq-dev/aeneas/releases/download/${AENEAS_VERSION}/aeneas-linux-x86_64.tar.gz" \
  .tools/downloads/aeneas.tar.gz "$AENEAS_SHA256" .tools/aeneas aeneas tgz
install_archive \
  "https://github.com/AeneasVerif/charon/releases/download/${CHARON_VERSION}/charon-linux-x86_64.tar.gz" \
  .tools/downloads/charon.tar.gz "$CHARON_SHA256" .tools/charon charon tgz

if [[ ! -x .tools/elan/bin/elan ]]; then
  elan_init=".tools/downloads/elan-init.sh"
  elan_tmp="${elan_init}.tmp.$$"
  tmp_paths+=("$elan_tmp")
  rm -f "$elan_tmp"
  curl -fsSL --retry 3 https://elan.lean-lang.org/elan-init.sh \
    -o "$elan_tmp"
  mv -f "$elan_tmp" "$elan_init"
  ELAN_HOME="$ROOT/.tools/elan" sh "$elan_init" \
    -y --no-modify-path --default-toolchain none
fi

# shellcheck source=env.sh
source scripts/env.sh
# Persist this in the project-local rustup settings before any other commands.
rustup set auto-self-update disable
rustup toolchain install "$VERUS_RUST_TOOLCHAIN" --profile minimal
rustup default "$VERUS_RUST_TOOLCHAIN"
rustup component add rustfmt clippy --toolchain "$VERUS_RUST_TOOLCHAIN"
rustup toolchain install "$CHARON_RUST_TOOLCHAIN" --profile minimal \
  --component rustc-dev,llvm-tools,rust-src,miri
elan toolchain install "$LEAN_TOOLCHAIN"
elan default "$LEAN_TOOLCHAIN"

echo
echo "Tool setup complete. Run: make check"
