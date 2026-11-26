# Open-source resources and how this toy relates to them

Reviewed on 2026-11-26.

## Best starting points

- [Verus tutorial and reference](https://verus-lang.github.io/verus/guide/) and
  [Verus examples](https://github.com/verus-lang/verus/tree/main/examples):
  intrinsic `requires`/`ensures` contracts, ghost specifications, proofs, loop
  invariants, mutable references, and `cargo verus` project setup.
- [Aeneas getting started](https://github.com/AeneasVerif/aeneas/blob/main/documentation/getting-started.md),
  [Aeneas overview](https://github.com/AeneasVerif/aeneas/blob/main/documentation/aeneas-overview.md),
  and the [official Lean tutorial](https://github.com/AeneasVerif/aeneas/tree/main/tests/lean/Tutorial):
  ordinary Rust → Charon LLBC → Aeneas → Lean, followed by extrinsic proofs.
- [Aeneas ICFP tutorial](https://github.com/AeneasVerif/icfp-tutorial): a
  self-contained Apache-2.0 tutorial with generated Lean files and exercises.

These are excellent, but the official Verus and Aeneas beginner tracks are
separate. This directory combines their basic ideas in one deliberately small
crate and makes the relationship between the two tracks explicit.

## Direct Verus-to-Lean research

[Vermilion](https://github.com/ilyasergey/vermilion) is an experimental Lean 4
backend for Verus. It translates Verus verification conditions into Lean
theorem statements, so Lean rather than Verus's SMT solver checks the
obligations. Its tutorial and examples are the most relevant existing work if
that tighter integration is the goal. It also contains a Curve25519 case study
comparing a Verus contract with an Aeneas/Lean specification.

Vermilion is not used here: this toy demonstrates standard Verus and standard
Aeneas as two independent workflows, without a custom Verus fork or a large
research toolchain. Its minimal pipeline can be tried with:

```bash
git clone https://github.com/ilyasergey/vermilion.git
cd vermilion
./scripts/build.sh   # substantial first-time build
./examples/m1-pipeline/run.sh
```

## Tool version management used for this project

Aeneas and Charon move quickly and must be compatible with each other and with
the Aeneas Lean library. Rather than inventing a version combination, this toy
uses the tested set recorded in hax's
[`defaults.toml`](https://github.com/pereq-dev/hax/blob/main/cli/cargo-hax/defaults.toml)
and checks downloads against the SHA-256 hashes in hax's
[`tools-manifest.toml`](https://github.com/pereq-dev/hax/blob/main/cli/cargo-hax/tools-manifest.toml):

- Aeneas `build-2b9e3ea`
- Charon `nightly-2026.10.31`
- Lean `v4.35.0`

The prebuilt Aeneas archive comes from the `pereq-dev/aeneas` fork used by hax;
its Lean library is pinned to the same revision in `proofs/lakefile.toml`.
Verus and `vstd` are pinned independently to matching releases.

For a larger project, [hax's Lean backend and tool manager](https://hax.cryspen.com/manual/tools/)
can automate Aeneas/Charon downloads and Lean project scaffolding. It is not a
dependency of this toy, so the underlying commands remain visible.

## Larger real-world examples

- [curve25519-dalek-lean-verify](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify):
  substantial Aeneas/Lean verification of cryptographic Rust code.
- [rust-lean](https://github.com/Verified-zkEVM/rust-lean): self-contained Hax
  and Aeneas studies of zero-knowledge components.
- [rust-lean-aeneas](https://github.com/e6qu/rust-lean-aeneas): an MIT-licensed,
  beginner-oriented series of Aeneas/Lean tutorials (without Verus).
