#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P)"
cd "$ROOT"
# shellcheck source=env.sh
source scripts/env.sh
# shellcheck source=versions.env
source scripts/versions.env

mkdir -p llbc proofs/Generated
export RUSTUP_TOOLCHAIN="$CHARON_RUST_TOOLCHAIN"

# The Verus feature is intentionally absent: Charon sees the ordinary Rust
# executable bodies, not Verus's verification-only macro expansion.
charon cargo --preset=aeneas --dest-file=llbc/verification_toy.llbc -- --locked
aeneas -backend lean llbc/verification_toy.llbc \
  -dest proofs/Generated -namespace VerifiedToy

echo "Generated proofs/Generated/VerificationToy.lean (do not edit it)."
