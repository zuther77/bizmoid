# Architecture

bizmoid is a macOS **menu-bar agent** (`LSUIElement`) built with Swift 6, AppKit, and SwiftUI. Capture and OCR stay usable offline; cloud vision/chat is opt-in.

## Layers

```text
App/         Composition root, menu bar, windows, capture/recording controllers
Features/    SwiftUI surfaces: Settings, Library, workspace UI
Core/        Models, OCR, providers, library/search, shortcuts, storage (no UI)
Tests/       Unit, Integration, UI (+ shared Support fakes)
```

| Layer | Owns | Does not own |
|---|---|---|
| **App** | `AppEnvironment`, hotkeys, ScreenCaptureKit bridges, Keychain, workspace controllers | Provider HTTP details, SQLite schema |
| **Features** | Settings panes, Library browser, assistant/composer views | Persistence paths, TCC prompts |
| **Core** | Settings model, OCR protocols, analysis sources, FTS/embeddings adapters | `NSWindow` lifecycle |

## Main flows

1. **Screenshot + assistant** — global shortcut → dim/select → PNG save → frozen overlay + floating chat → OCR locally → optional streaming analysis via configured provider.
2. **Quick Copy** — shortcut → select → on-device OCR → clipboard. No provider, no library write unless the user opts into history.
3. **Recording** — shortcut → region/display (optional audio) → local `.mov` → video workspace with moments + follow-up chat.
4. **Library** — SQLite under Application Support; FTS5 always; semantic search via an OS embedding adapter when available.

## Key types (entry points)

- `BizmoidApp` / `AppEnvironment` — wiring
- `CaptureCoordinator` / `RecordingCoordinator` — still vs video capture
- `ScreenshotWorkspaceController` / `VideoWorkspaceController` — workspace lifecycle
- `SQLiteLibraryStore` — durable history
- `AnalysisSource` + factory — chat/vision providers
- `TextRecognizer` + factory — Apple Vision or Custom API OCR

## Storage locations

| Data | Default path |
|---|---|
| Settings JSON | `~/Library/Application Support/bizmoid/settings.json` |
| Library DB | `~/Library/Application Support/bizmoid/library.sqlite` |
| Screenshots | `~/Pictures/bizmoid/` (configurable) |
| Recordings | `~/Movies/bizmoid/` (configurable) |
| API keys | Keychain (never in settings JSON) |

## Defaults (editable in Settings)

Screenshot `⌘⇧8` · Recording `⌘⇧9` · Quick Copy `⇧⌘H`
