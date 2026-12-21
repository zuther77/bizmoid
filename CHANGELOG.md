# Changelog

All notable changes to bizmoid are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-21

### Added

- Ghost Mode reduces visible selection and recording overlays and requests that assistant windows be excluded from screen sharing. Selection outlines are hidden while it is enabled; exclusion depends on macOS and the sharing app.
- On-device voice dictation for screenshot and recording assistant messages, with microphone and speech recognition permission prompts. Dictated text is added to the draft for review before sending.

### Changed

- Public `docs/` for developers and agents; private maintainer notes live in local `docs-internal/` (gitignored).

## [0.1.0] - 2026-11-28

### Added

- Local-first macOS menu-bar app: region screenshots with floating AI assistant, Quick Copy OCR, screen recording with post-analysis, and a searchable library.
- BYOK / compatible endpoints / Ollama vision providers with cloud consent controls; secrets in Keychain.
- Editable global shortcuts (defaults: screenshot `⌘⇧8`, recording `⌘⇧9`, Quick Copy `⇧⌘H`).
- Icon Composer app icon and MIT license.
- First GitHub Releases DMG (`bizmoid-0.1.0.1.dmg`).

### Notes

- Early DMG may be Apple Development–signed (not Developer ID / notarized). Gatekeeper may require right-click → Open until a notarized build replaces it.

[Unreleased]: https://github.com/zuther77/bizmoid/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/zuther77/bizmoid/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/zuther77/bizmoid/releases/tag/v0.1.0
