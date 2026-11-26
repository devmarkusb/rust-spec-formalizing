# AGENTS.md

## Project overview

This is a small verification toy using one Rust implementation in two independent
tracks: Verus contracts checked with Z3, and Charon/Aeneas extraction to Lean with
handwritten correctness proofs. The default Cargo build contains ordinary Rust;
the optional `verus` feature enables verification annotations.

The project intentionally covers safe, sequential Rust only. Read `docs/TRUST.md`
before changing specifications or interpreting what a successful check proves.

## Build commands

Run commands from the repository root. The pinned bootstrap supports x86_64 Linux.

- `make setup`: download and install the pinned tools below `.tools/`; this requires
  network access and is only needed when the local tools are absent or updated.
- `source scripts/env.sh`: select the project-local Rust, Verus, Charon, Aeneas,
  and Lean tools for direct commands in the current Bash shell.
- `make verus-build`: run `cargo verus build --locked --features verus`.
- `make extract`: regenerate LLBC and the Lean model from the default-feature Rust
  crate using `scripts/extract.sh`.
- `make lean`: run `lake build` in `proofs/` with the project-local environment.
- `make check`: run the complete formatting, linting, test, verification,
  extraction, Lean, and unfinished-proof pipeline sequentially.

## Test commands

- `make test`: run `cargo test --locked` with default features.
- `make verus`: run `cargo verus verify --locked --features verus` without compiling
  the feature-enabled crate.
- `make check`: run the full cross-tool validation, including `cargo verus build`.

Do not substitute `cargo test --all-features`: ordinary tests intentionally use the
default-feature configuration, while Verus requires its own Cargo subcommand.

## Formatting and linting

- `make fmt`: format Rust with the pinned `rustfmt` through `cargo fmt`.
- `make lint`: run `cargo clippy --locked --all-targets -- -D warnings` with default
  features. Do not use `--all-features`; Verus has its own verification commands.
- `make check`: includes `cargo fmt --check` and the Clippy command above.
- `.pre-commit-config.yaml`: optional staged-whitespace, Rust formatting, and Clippy
  checks for users who install and enable `pre-commit`; it is not part of bootstrap.
- No separate ShellCheck or Lean formatting/linting target is configured.

## Architecture and important directories

- `src/lib.rs`: the single executable implementation, unit tests, and optional Verus
  specifications and proof hints.
- `proofs/Generated/VerificationToy.lean`: committed Aeneas output, recreated by
  `make extract`; never hand-edit it.
- `proofs/VerificationToy/Properties.lean`: handwritten Lean specifications and
  correctness proofs.
- `proofs/VerificationToy.lean`: imports the generated model and handwritten proofs.
- `llbc/`: generated, ignored Charon intermediate output.
- `scripts/`: local tool setup, environment selection, extraction, and full checks.
- `.github/workflows/ci.yml`: GitHub Actions verification and generated-file
  freshness checks using the same project-local pipeline.
- `scripts/versions.env`, `Cargo.toml`, `proofs/lakefile.toml`, and
  `proofs/lean-toolchain`: coordinated toolchain and dependency pins.
- `docs/TRUST.md`: verification guarantees, assumptions, and limitations.

This is one integrated project, not a monorepo; subdirectory-specific agent rules
are not currently needed.

## Coding conventions

- Keep one executable Rust source of truth. Do not add a second Rust model for
  either verification track.
- Keep Verus annotations behind `feature = "verus"`; Charon must continue to see
  ordinary default-feature Rust bodies.
- When behavior or contracts change, update the Rust tests, Verus annotations, and
  handwritten Lean theorems together. The Verus `spec_clamp` and Lean `specClamp`
  are separate handwritten definitions, not formally linked.
- Preserve preconditions, checked-arithmetic semantics, loop invariants, and
  termination measures. Never weaken a specification, remove a proof obligation,
  or introduce `sorry`/`admit` merely to make validation pass.
- Treat Verus/`vstd` and Aeneas executable/library versions as coordinated pins;
  update them together rather than bumping an isolated manifest entry.

## Testing expectations

- Add or update concrete Rust unit tests for behavior changes.
- Every public executable function is expected to retain both a Verus contract and
  a Lean correctness theorem; extend both tracks when adding public functions.
- After changing Rust, regenerate the model with `make extract` and update the
  handwritten Lean proofs as needed. `lake build` alone does not check freshness.
- Use `make check` as the final validation for Rust, Verus, extraction, or Lean
  changes. It also rejects `sorry` and `admit` in the checked Lean source trees.

## Files and directories agents must not edit without explicit approval

- Never manually edit `proofs/Generated/**` or `llbc/**`. Regenerate them with
  `make extract` only when generation is part of the requested source change.
- Do not manually edit `Cargo.lock` or `proofs/lake-manifest.json`; dependency and
  lockfile updates require explicit approval.
- Do not change toolchain versions, archive hashes, or dependency revisions without
  explicit approval; these are coordinated, supply-chain-sensitive updates.
- Do not edit or commit local tool/build state in `.tools/`, `.cache/`, `target/`,
  or `proofs/.lake/`.

## Security and privacy constraints

No application credentials, deployment configuration, authentication, payments, or
data migrations are present. The sensitive workflow is tool bootstrap: `make setup`
downloads and executes third-party toolchains. Keep installation project-local, do
not add `sudo` or global installation steps, and review version/hash changes before
running an updated bootstrap. Do not store secrets in agent configuration.

## Git and remote workflow

- **Never push without approval:** do not run `git push`, force-push, or any
  equivalent flow (`gh`, IDE sync, and similar) that publishes local commits to a
  remote unless the user explicitly requests it.
- Local inspection with `git status` and `git diff` is allowed. Do not commit,
  rebase, reset, or otherwise mutate Git state unless the user explicitly requests
  and confirms that operation.

## Review checklist before final response

1. Inspect `git status --short` and the relevant diff; run `git diff --check` for
   tracked text changes. Ensure no local tool state or unintended generated output
   is included.
2. For implementation, specification, extraction, or proof changes, run `make check`.
   For changes limited to agent documentation, a build is not necessary.
3. Confirm generated Lean changes, when expected, came from `make extract`, and that
   Rust, Verus, and handwritten Lean specifications remain consistent.
4. Report exactly which checks ran and their results. State any unrun checks,
   environment limitations, or remaining verification assumptions explicitly.
