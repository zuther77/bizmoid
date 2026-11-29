# Build

## Requirements

- macOS 27+
- Xcode 27 with the macOS 27 SDK
- Swift 6, strict concurrency

Deployment target is **27.0**. Earlier OS support is out of scope for now.

## Project ownership

**Xcode owns `bizmoid.xcodeproj`.** Edit target membership in Xcode when you add files under `App/`, `Features/`, or `Core/`. Tick **bizmoid**, **bizmoidUnitTests**, and **bizmoidIntegrationTests** for shared sources. Unit/integration bundles compile those sources directly (they do not launch the menu-bar app).

`scripts/generate_project.rb` is bootstrap-only and refuses to run without `--force`.

## Signing

```sh
cp Config/Local.xcconfig.example Config/Local.xcconfig
# set DEVELOPMENT_TEAM (and prefer Apple Development for stable Screen Recording TCC)
```

`Config/Local.xcconfig` is gitignored. Without it, builds may be ad-hoc signed and macOS may re-prompt for Screen Recording after rebuilds.

## Scripts

```sh
./scripts/build.sh [Debug|Release]
./scripts/run.sh                         # Debug build + launch
./scripts/test.sh [unit|integration|ui|fast|all]
./scripts/package-dmg.sh [/path/to/bizmoid.app]
```

If a nested macOS sandbox breaks Swift macros (`malformed response`):

```sh
BIZMOID_DISABLE_SWIFT_SANDBOX=1 ./scripts/build.sh
```

## Tests

| Suite | What it covers |
|---|---|
| Unit | Models, coordinators, library, shortcuts, fakes |
| Integration | File/settings/store behavior on disk |
| UI | Launches the real app (needs a logged-in Mac + Accessibility for the runner) |

Default: `./scripts/test.sh` runs unit + integration (`fast`).
