# Extending bizmoid

## Add a chat / vision provider

1. Implement `AnalysisSource` in `Core/Providers/` (streaming, cancellation, capability checks).
2. Register it in `AnalysisSourceFactory` / provider profile kinds.
3. Add Settings UI under `Features/Settings/Panes/ProvidersSettingsPane.swift` if users must configure endpoint or model.
4. Store secrets via the Keychain secret store — never in `settings.json`.
5. Cover with unit tests using a fake `HTTPTransport` / scripted responses.

Respect cloud consent: do not upload capture bytes until the active privacy policy allows it.

## Add or change OCR

- **Apple Vision** — default on-device path via the text recognizer factory.
- **Custom API** — OpenAI-compatible or Anthropic-style protocol presets; configure in Settings > OCR.

New engines should conform to the existing recognizer protocol and be selected through `OCREngineChoice` / factory wiring. Add unit tests with a fake recognizer; Vision itself may not run inside nested sandboxes.

## Add a Settings pane

1. Create a SwiftUI pane under `Features/Settings/Panes/`.
2. Hook it into the Settings window navigation.
3. Persist durable preferences on `AppSettings` (versioned JSON). Keep credentials in Keychain.

## Library / search

- Schema and FTS live in `SQLiteLibraryStore`.
- Semantic search uses a `TextEmbedding` adapter (OS embeddings when available) — do not bundle large weight files without an explicit product decision.
- Post `Notification.Name.bizmoidLibraryDidChange` after mutations so the Library UI refreshes.

## Tests checklist for new code

- Prefer unit tests with fakes (no network, no TCC).
- Add new `App/` / `Features/` / `Core/` files to **all three** compile targets in Xcode (app + unit + integration).
- Do not assert against live Keychain inside the agent sandbox; those tests pass on a normal Mac outside nested sandboxing.
