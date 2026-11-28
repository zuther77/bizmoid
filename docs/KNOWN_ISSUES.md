# Known issues

Only open, deferred, or still-relevant mitigations. Resolved / accepted / fixed rows are dropped after the decision lands.

| ID | Milestone | Severity | Issue | Status |
|---|---|---|---|---|
| KI-002 | M0 | Low | Only Xcode 27 beta / macOS 27.3 was available. The deployment target is macOS 27.0 (D-010), so the app is not expected to run on macOS 26. | Deferred: backwards compatibility to macOS 26 is a later task (see D-010). |
| KI-003 | M0 | Low | Menu-bar status item still uses SF Symbol `camera.viewfinder` rather than a template derived from the app icon. | App icon (aperture + neural) is in `AppIcon.appiconset`; menu-bar template optional polish. |
| KI-004 | M0 | Low | `Config/Shared.xcconfig` signs ad-hoc, so an ad-hoc build gets a new identity each time and macOS may re-prompt for Screen Recording because TCC ties the grant to the signature. | Mitigated: targets use Apple Development with the owner's team. A fresh clone needs its own team in Xcode. |
| KI-005 | M0 | Low | Granting Screen Recording through the system prompt usually takes effect only after relaunching bizmoid. The Privacy pane can still show "Not requested" or "Denied" until then. | Mitigated in M1 (D-016): capture alerts offer "Relaunch bizmoid". The Privacy pane itself does not yet offer it. |
| KI-006 | M0 | Info | Building inside another macOS sandbox (some CI runners, agent harnesses) fails with "external macro implementation type ... produced malformed response". | Workaround: `BIZMOID_DISABLE_SWIFT_SANDBOX=1 scripts/build.sh`. Not needed on a normal developer Mac. |
| KI-007 | M0 | Low | Shortcut display names only cover a fixed US-layout table (letters, digits, punctuation, Space/Return/Tab/Delete/Esc, arrows, F1–F12). Other keys show as `Key <code>`. | Open. |
| KI-011 | M1 | Low | The live system-shortcut check (`CopySymbolicHotKeys`) failed in the agent sandbox, so only the fallback path ran there. | Open: confirm Settings > Shortcuts against a live system list on a real Mac (e.g. try ⌘Space or ⌘⇧4). |
| KI-013 | M1 | Low | The shortcut recorder uses a fixed US-layout key-name table. | Open (screenshot/recording folders are choosable in Settings > Storage). |
| KI-018 | M1 | Low | DRM / protected-video capture (TEST_MATRIX item 11) was not tested because no protected-content source was available. The blank-capture warning has not been seen on a real protected window. | Open: test with a protected video source, or accept the warning as untested. |
| KI-020 | M2 | Medium | No checked-in OCR image fixtures or automated OCR speed benchmark. Recognition is covered by unit tests with a fake recognizer, ad-hoc scripts outside the sandbox, and manual checks. | Open: add fixtures under `Tests/Fixtures/` and an integration test that runs on a real Mac; record p50/p95. |
| KI-023 | M3 | Low | Optional workspace chrome not built: minimize, zoom/fit, detach of the capture, stored panel position; no UI test that opens a workspace with a synthetic image. | Open. |
| KI-024 | M3 | Low | Shift+Return inserts at the end of the message, not at the cursor (SwiftUI text field). Tab reaches assistant buttons only when Keyboard navigation is on (macOS default is off). | Open for the insertion-point case; Tab follows the system setting by design. |
| KI-025 | M4 | Low | `SecretStoreTests` fail inside the agent sandbox (`keychainFailed`). They pass when the unit bundle runs outside it. | Open: run `xcrun xctest` for the unit bundle outside the agent sandbox before shipping a tagged release. |
