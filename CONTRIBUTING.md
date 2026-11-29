# Contributing to bizmoid

Thanks for helping. Bug reports, fixes, docs, and focused features are welcome.

## Quick start

1. Fork and clone
2. Copy signing config:
   ```sh
   cp Config/Local.xcconfig.example Config/Local.xcconfig
   ```
   Set your `DEVELOPMENT_TEAM` (do not commit this file).
3. Build and run:
   ```sh
   ./scripts/run.sh
   ```
   Or open `bizmoid.xcodeproj` in Xcode 27+.

More detail: [docs/build.md](docs/build.md).

## Project rules

- **Xcode owns `bizmoid.xcodeproj`.** Add new sources to the app + unit + integration targets in Xcode.
- Match existing Swift 6 / strict-concurrency style; keep changes surgical.
- Prefer unit tests with fakes over live network or TCC.
- Update [CHANGELOG.md](CHANGELOG.md) under `[Unreleased]` for user-facing changes.
- Update [docs/](docs/) when you change architecture, build steps, or extension points.

## Pull requests

- Branch from `main`; keep PRs focused
- Describe what / why; include a short test plan
- Run `./scripts/test.sh` (or at least `unit`) before requesting review

## Code of conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
