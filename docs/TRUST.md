# What is proved, and what is trusted

This toy uses **two independent verification tracks**. A green `make check`
does not merge their trust models.

## Track 1: Verus

`cargo verus verify --features verus` checks contracts attached directly to the
Rust functions. Verus turns the code and specifications into verification
conditions and discharges them with Z3.

The trusted base includes the Rust/Verus front ends, Verus's encoding and
verification-condition generation, Z3, and the meaning of the handwritten
contracts. The contracts are only as strong as their preconditions:

- `clamp`: requires `lo <= hi`;
- `mul2_add1`: requires the mathematical result to fit in `u32`;
- `incr`: requires the old value to be below `u32::MAX`;
- `count_to`: has no precondition.

## Track 2: Charon + Aeneas + Lean

With the `verus` feature disabled, Charon extracts the ordinary Rust crate to
LLBC. Aeneas translates that LLBC into Lean definitions in the `RustM` monad.
`RustM` can represent successful returns, failures such as overflow or panic,
and divergence. The `spec` theorems in `VerificationToy/Properties.lean` prove
successful returns and their postconditions under the stated hypotheses.

Lean's kernel checks those proofs. The trusted base therefore includes Lean's
kernel, the Aeneas Lean library and its semantics, Charon and Aeneas's
translation from Rust, and the handwritten Lean specifications. Aeneas's `step`
and arithmetic tactics are proof-producing automation; they are not trusted in
the same way as an external answer from an SMT solver, because Lean checks the
resulting proof terms.

## Important limits

- The two tracks share the **Rust source-level executable bodies**, not a
  verified common intermediate representation. Verus processes the
  feature-enabled macro expansion; Charon processes the default-feature build.
- `spec_clamp` in Verus and `specClamp` in Lean are intentionally similar but
  are separate handwritten definitions. No theorem in this toy formally
  relates the Verus and Lean specification languages.
- Verification is at the Rust/model level. Compiling and running the binary
  also requires trusting the Rust compiler and platform.
- This is safe, sequential, small Rust. It demonstrates no unsafe code,
  concurrency, raw pointers, FFI, or verification of the Rust standard library.
- The committed generated Lean file is not independently checked for freshness
  by `lake build`; `make check` regenerates it before building. Editing it by
  hand is pointless because extraction overwrites it.

For a direct Verus → Lean research pipeline, see Vermilion in
[`RESOURCES.md`](RESOURCES.md).
