# bizmoid

Capture what’s on your screen. Understand it without leaving your flow.

**bizmoid** is a local-first macOS menu-bar app for region screenshots, screen recording, on-device OCR, and AI follow-up chat — with your own API keys or a local model.

[Download](https://github.com/zuther77/bizmoid/releases) · [Docs](docs/) · [License](LICENSE)

---

## Features

- **Screenshot + assistant** — select a region, keep a frozen overlay, chat beside it
- **Quick Copy** — offline OCR to the clipboard; no provider required
- **Recording** — region or display capture, then moments and follow-up analysis
- **Library** — local history with full-text and on-device semantic search
- **Your models** — BYOK, compatible endpoints, or Ollama vision

**Shortcuts (editable):** Screenshot `⌘⇧8` · Recording `⌘⇧9` · Quick Copy `⇧⌘H`

## Requirements

- macOS 27+
- Screen Recording permission (Microphone optional)

## Install

1. Download the latest DMG from [Releases](https://github.com/zuther77/bizmoid/releases)
2. Drag **bizmoid** to Applications
3. Grant Screen Recording; relaunch once if prompted

> First launch may show a Gatekeeper prompt for internet downloads. Prefer **Open** from the context menu if macOS blocks the app.

## Build from source

```sh
cp Config/Local.xcconfig.example Config/Local.xcconfig  # set your team
./scripts/build.sh
./scripts/run.sh
```

Open `bizmoid.xcodeproj` in Xcode for the usual ⌘R / ⌘U workflow.

## Privacy

Captures and library data stay on your Mac. Cloud analysis runs only with an explicit provider and consent policy. Secrets live in Keychain.

## License

[MIT](LICENSE)
