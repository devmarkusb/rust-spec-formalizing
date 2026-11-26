#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P)"
cd "$ROOT"
# shellcheck source=env.sh
source scripts/env.sh

printf '\n==> Rust formatting, Clippy, and unit tests\n'
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked

printf '\n==> Verus verification and compilation (intrinsic Rust contracts)\n'
cargo verus build --locked --features verus

printf '\n==> Fresh Charon + Aeneas extraction\n'
scripts/extract.sh

printf '\n==> Lean generation check and handwritten proofs\n'
cd proofs
lake build
cd ..

printf '\n==> No unfinished Lean proofs\n'
if grep -RInE '\b(sorry|admit)\b' \
  proofs/Generated proofs/VerificationToy proofs/VerificationToy.lean --include='*.lean'; then
  echo "Unfinished proof found." >&2
  exit 1
fi

printf '\nAll Rust, Verus, Aeneas, and Lean checks passed.\n'
