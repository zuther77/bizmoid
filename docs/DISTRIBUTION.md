# Distribution (M10)

bizmoid ships as a **Developer ID signed, notarized DMG** attached to **GitHub Releases** (D-003). App Store / sandboxed packaging is out of scope.

## Versioning

- Marketing version: `MARKETING_VERSION` in `bizmoid.xcodeproj` (currently `0.1.0`).
- Build number: `CURRENT_PROJECT_VERSION` (integer; bump for every distributed build).
- `AppVersion.displayString` reads these from the bundle at runtime.

## Local developer signing

1. Copy `Config/Local.xcconfig.example` → `Config/Local.xcconfig` (gitignored).
2. Set `DEVELOPMENT_TEAM` and prefer Apple Development so Screen Recording TCC stays stable (KI-004).
3. Release builds enable the hardened runtime (`Shared.xcconfig` / project Release settings).

## Release checklist (GitHub Releases DMG)

1. Bump `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` as needed.
2. `BIZMOID_DISABLE_SWIFT_SANDBOX=1 ./scripts/test.sh all` on a real Mac (unit, integration, UI).
3. Archive in Xcode (Release, **Developer ID Application**).
4. Notarize and staple (`xcrun notarytool` / `stapler`) for Gatekeeper.
5. Package: `./scripts/package-dmg.sh /path/to/notarized/bizmoid.app` → `dist/bizmoid-<version>.dmg`.
6. Create a GitHub Release for the version tag and attach the DMG (and checksum if desired).
7. Smoke-test the notarized app from the DMG on a clean Mac: launch, Screen Recording prompt, Quick Copy without a provider, Library search offline.
8. Note remaining items from `docs/KNOWN_ISSUES.md` in the release notes.

## Privacy gates before shipping

- No provider keys or OCR/prompt bodies in ordinary diagnostics (`DiagnosticsTests`).
- Cloud consent cancel leaves zero network upload for that request.
- Quick Copy does not write history unless the user opts in.
- Library Clear All / retention only delete when the user configured or confirmed them.
