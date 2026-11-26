.PHONY: setup test lint verus verus-build extract lean check fmt

setup:
	./scripts/setup.sh

test:
	@bash -c 'source scripts/env.sh && cargo test --locked'

lint:
	@bash -c 'source scripts/env.sh && cargo clippy --locked --all-targets -- -D warnings'

verus:
	@bash -c 'source scripts/env.sh && cargo verus verify --locked --features verus'

verus-build:
	@bash -c 'source scripts/env.sh && cargo verus build --locked --features verus'

extract:
	./scripts/extract.sh

lean:
	@bash -c 'source scripts/env.sh && cd proofs && lake build'

fmt:
	@bash -c 'source scripts/env.sh && cargo fmt'

check:
	./scripts/check.sh
