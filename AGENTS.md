# AGENTS - min-agent-rs

## Local merge gate (runs in addition to hosted CI)

This repo is public. Its hosted GitHub Actions CI stays on. The local check below runs in addition to it: both must be green before a merge.

Before you open a PR, and again before you merge one:

1. Work out what the change touches: code paths, the UI, data or schema, config, or deploy.
2. Run `scripts/verify.sh` (the ci.yml steps: fmt, clippy `-D warnings`, tests, acceptance and held-out evals, release size; MSRV and cargo-deny when installed). It must exit 0.
3. Then test what verify does not cover:
   - Web: start the app locally and load each page or route you changed.
   - iOS/macOS: build the scheme on this Mac (`xcodebuild ... build test`) and launch it in the Simulator when the UI changed.
   - Data, schema, or migrations: run them against a local copy, never prod.
4. Put a "Local gate" block in the PR body: the commands you ran, the commit SHA, pass or fail, and anything you could not test, with the reason.
5. Merge only when the gate passed on the PR's head commit. If you push again, run it again.

Rules:
- Don't add new GitHub Actions workflows without Jim's OK. The existing hosted CI stays on and is not a substitute for the local gate.
- Never merge red. If verify fails on code you didn't touch, say so in the PR and stop.
- After a Railway deploy, smoke-test the live URL: it loads, sign-in works, and real data shows. If it fails, roll back to the last good deploy and open a fix PR.
- Codex and Cursor review comments still count. Fix the real issues before merging.
