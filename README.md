# bizmoid

Capture what’s on your screen. Understand it without leaving your flow.

**bizmoid** is a local-first macOS menu-bar app for region screenshots, screen recording, on-device OCR, and AI follow-up chat — with your own API keys or a local model.


<p>
  <a href="https://github.com/zuther77/bizmoid/releases/latest"><img src="https://img.shields.io/github/v/release/zuther77/bizmoid?style=flat-square&label=release" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/macOS-27%2B-black?style=flat-square&logo=apple&logoColor=white" alt="macOS 27+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/zuther77/bizmoid?style=flat-square" alt="MIT license"></a>
</p>

[Download](https://github.com/zuther77/bizmoid/releases) · [Docs](docs/) · [Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [License](LICENSE)

---

## Demo

<video src="bizmoid-demo.mp4" controls playsinline width="100%">
  <a href="bizmoid-demo.mp4">Watch the demo (bizmoid-demo.mp4)</a>
</video>

## Features

- **Screenshot + assistant** — select a region, keep a frozen overlay, chat beside it
- **Quick Copy** — offline OCR to the clipboard; no provider required
- **Recording** — region or display capture, then moments and follow-up analysis
- **Library** — local history with full-text and on-device semantic search
- **Your models** — BYOK, compatible endpoints, or Ollama vision

**Shortcuts (editable):** Screenshot `⌘⇧8` · Recording `⌘⇧9` · Quick Copy `⇧⌘H`

## Usage 


` cmd + shift + H` - Quick copy 

` cmd + shift + 8` - Screenshot Assistant 

` cmd + shift + 9` - Screen Recording Assistant 

These are default shortcuts and are remappable

PS: There is a setting called - "Allow screenshots and recordings of the assistant" in Settings > Privacy. Turning this off hides the app from Mac's native screen capture tool as well as screen recordings.

## Requirements

- macOS 27+
- Screen Recording permission (Microphone optional)

## Install

1. Download the latest DMG from [Releases](https://github.com/zuther77/bizmoid/releases)
2. Drag **bizmoid** to Applications
3. Grant Screen Recording; relaunch once if prompted

> First launch may show a Gatekeeper prompt for internet downloads. Prefer **Open** from the context menu if macOS blocks the app.
> Working on getting this app notarized by Apple. 

## Build from source

```sh
cp Config/Local.xcconfig.example Config/Local.xcconfig  # set your team
./scripts/build.sh
./scripts/run.sh
```

Open `bizmoid.xcodeproj` in Xcode for the usual ⌘R / ⌘U workflow. See [docs/build.md](docs/build.md).

## Architecture

Menu-bar agent with `App/` (wiring + capture), `Features/` (UI), and `Core/` (models, OCR, providers, library). Details: [docs/architecture.md](docs/architecture.md).

## Privacy

Captures and library data stay on your Mac. Cloud analysis runs only with an explicit provider and consent policy. Secrets live in Keychain. More: [docs/privacy.md](docs/privacy.md).

## License

[MIT](LICENSE)
