# Privacy

bizmoid is **local-first**. Captures, library rows, and settings live on the Mac. Network use is limited to providers the user configures.

## What stays local

- Screenshots and recordings on disk (default Pictures/Movies folders)
- Library database and FTS index
- On-device OCR (Apple Vision)
- Quick Copy clipboard path (no provider required)
- Settings JSON (no API keys)

## What may leave the device

Only when the user has a cloud (or remote) provider configured **and** the consent policy allows the request:

- Image bytes or sampled video frames
- User prompts and chat history for that session
- Optional audio/transcript-related payloads if a future path enables them

Canceling a consent prompt must result in **zero** upload for that request.

## Secrets

Provider API keys and OAuth tokens are stored in **Keychain**, not in Application Support JSON. Diagnostics must not log keys or raw OCR/prompt bodies.

## Permissions

| Permission | Why |
|---|---|
| Screen Recording | Screenshots, Quick Copy, recordings (TCC) |
| Microphone | Optional, only if recording mic audio is enabled |

Granting Screen Recording often requires a relaunch before capture works.

## Retention

Settings > Storage can purge by retention window, remove missing media references, or clear all history after confirmation.
