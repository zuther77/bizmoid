# bizmoid

A native, local-first macOS menu-bar app for capturing what’s on your screen and talking about it with an AI assistant — without breaking your workflow.

Press a shortcut, select a region, and get a frozen capture with a floating chat panel beside it. Or skip the model entirely and copy on-screen text with on-device OCR.

**Product promise:** understand, discuss, annotate, search, and reuse what’s on your screen without unnecessarily uploading content.

## What it does

- **Screenshot + assistant** — dim the desktop, drag a region, keep a frozen overlay, and chat about the image with streaming replies, annotations, and action chips.
- **Quick Copy** — offline OCR to the clipboard with no provider configured and no network.
- **Screen recording** — region or display capture (optional system audio / mic), then post-recording analysis, moments, and follow-up chat.
- **Local library** — screenshots, recordings, and conversations stored on disk; full-text and on-device semantic search.
- **Your models** — bring your own API keys, OpenAI-compatible / Anthropic-style endpoints, or local Ollama vision models. Cloud sends need explicit consent.

Defaults (editable in Settings): screenshot `⌘⇧8`, recording `⌘⇧9`, Quick Copy `⇧⌘H`.

## Requirements

- macOS 27+ (deployment target 27.0; earlier OS support is deferred)
- Xcode 27 with the macOS 27 SDK to build from source
- Screen Recording permission (and Microphone if you enable it)

## Install

Download a notarized DMG from [GitHub Releases](https://github.com/zuther77/bizmoid/releases), open it, and drag **bizmoid** to Applications. Grant Screen Recording when prompted (you may need to relaunch once).

## Build from source

```sh
# optional: stable signing so Screen Recording survives rebuilds
cp Config/Local.xcconfig.example Config/Local.xcconfig
# edit DEVELOPMENT_TEAM in Local.xcconfig

scripts/build.sh          # Debug
scripts/run.sh            # build Debug and launch (menu bar: camera.viewfinder)
scripts/test.sh           # unit + integration (default)
```

Open `bizmoid.xcodeproj` in Xcode for the usual ⌘R / ⌘U workflow. **Xcode owns the project file** — edit membership there when you add sources.

If a nested sandbox breaks Swift macros (`malformed response`), use `BIZMOID_DISABLE_SWIFT_SANDBOX=1` with the scripts.

Release packaging for GitHub Releases: notarize a Developer ID build, then `scripts/package-dmg.sh /path/to/bizmoid.app`. See [`docs/DISTRIBUTION.md`](docs/DISTRIBUTION.md).

## Layout

```text
App/        menu-bar app, composition root, windows, permissions
Features/   Settings, capture, workspace, library, OCR UI
Core/       models, capture, OCR, providers, library, search, shortcuts
Tests/      Unit, Integration, UI, Support
docs/       PRD, design, plan, decisions, test matrix, known issues
scripts/    build, test, run, package-dmg
```

## Docs

| Doc | Purpose |
|---|---|
| [`docs/bizmoid_PRD.md`](docs/bizmoid_PRD.md) | Product requirements |
| [`docs/bizmoid_Design_Spec.md`](docs/bizmoid_Design_Spec.md) | Design |
| [`docs/bizmoid_Implementation_Plan.md`](docs/bizmoid_Implementation_Plan.md) | Milestone plan |
| [`docs/DECISIONS.md`](docs/DECISIONS.md) | Accepted product/tech decisions |
| [`docs/TEST_MATRIX.md`](docs/TEST_MATRIX.md) | Manual test gates |
| [`docs/KNOWN_ISSUES.md`](docs/KNOWN_ISSUES.md) | Open limitations |
| [`docs/DISTRIBUTION.md`](docs/DISTRIBUTION.md) | Signing, notarization, DMG releases |

## License

[MIT](LICENSE) © 2026 Shreeraj Pawar
