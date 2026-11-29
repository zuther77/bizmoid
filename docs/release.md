# Release

Target channel: **GitHub Releases** DMG (not Mac App Store). Ideal path is Developer ID + notarization; early builds may ship Development-signed with Gatekeeper notes.

## Versioning

- `MARKETING_VERSION` — user-facing (e.g. `0.1.0`)
- `CURRENT_PROJECT_VERSION` — integer build; bump every distributed binary
- Record changes in [CHANGELOG.md](../CHANGELOG.md)

## Checklist

1. Update CHANGELOG (`Unreleased` → version section).
2. Bump marketing/build numbers in the Xcode project.
3. On a real Mac: `BIZMOID_DISABLE_SWIFT_SANDBOX=1 ./scripts/test.sh all`
4. Archive **Release** with **Developer ID Application** when available.
5. Notarize and staple (`notarytool`, `stapler`).
6. `./scripts/package-dmg.sh /path/to/notarized/bizmoid.app` → `dist/bizmoid-<version>.<build>.dmg`
7. Tag `vX.Y.Z`, create the GitHub Release, attach DMG + SHA-256.
8. Smoke-test from the DMG: launch, Screen Recording, Quick Copy offline, Library search.

## Without Developer ID yet

You can still ship a DMG from a Release build for testers. Document that Gatekeeper may require right-click → **Open** or clearing quarantine. Replace the asset once notarization is available.

## Privacy gates before tagging

- No secrets in diagnostics
- Consent cancel ⇒ no upload
- Quick Copy history remains opt-in
- Clear All / retention only after user action
