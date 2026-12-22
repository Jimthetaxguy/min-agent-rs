#!/usr/bin/env bash
# Local merge gate: runs the same steps as .github/workflows/ci.yml.
set -euo pipefail
cd "$(dirname "$0")/.."

cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo build --locked
python3 tests/acceptance.py target/debug/min-agent
python3 tests/test_heldout_eval.py
python3 tests/heldout_eval.py target/debug/min-agent
./scripts/check-release-size.sh

# MSRV and cargo-deny run when their tools are present locally.
if command -v rustup >/dev/null 2>&1 && rustup toolchain list | grep -q '^1\.88'; then
  cargo +1.88 check --locked --all-targets
else
  echo "skipped: MSRV check (rustup toolchain 1.88 not installed)"
fi
if command -v cargo-deny >/dev/null 2>&1; then
  cargo deny check advisories bans licenses sources
else
  echo "skipped: cargo deny (cargo-deny not installed)"
fi
echo "verify: OK"
