# Source this file; do not execute it.
# All downloaded tools and caches live below this project directory.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P)"
export ROOT
export RUSTUP_HOME="$ROOT/.tools/rustup"
export CARGO_HOME="$ROOT/.tools/cargo-home"
export ELAN_HOME="$ROOT/.tools/elan"
export XDG_CACHE_HOME="$ROOT/.cache"
export CARGO_TARGET_DIR="$ROOT/target"
export PATH="$ROOT/.tools/verus:$ROOT/.tools/charon:$ROOT/.tools/aeneas:$ELAN_HOME/bin:$CARGO_HOME/bin:$PATH"
export GIT_TERMINAL_PROMPT=0
unset RUSTUP_TOOLCHAIN
