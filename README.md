# Bloxstrap iOS — Theos source prototype

## Build
1. Install Theos and an iOS SDK on a Mac/Linux build environment.
2. Put this folder at `Bloxstrap/`.
3. Run `make package`.

## What this prototype does
- Adds a translucent floating Bloxstrap panel in the Roblox app process.
- Provides hide/show bubble, FastFlags JSON text area, Performance and Grey Sky preset buttons.
- Saves the entered text and selected preset locally in NSUserDefaults.

## Important limitations
This is a UI/source prototype, not a working FastFlags engine:
- `Apply` only saves the JSON text locally. It does not inject flags into Roblox.
- Grey Sky is a preset label only; no verified iOS-compatible flag is included.
- `Rejoin` displays instructions; it does not select a server or automatically rejoin.
- It does not unlock 120 FPS. iPhone 13 has a 60 Hz display.
- Roblox updates can change bundle behavior and may reject modified app packages.

## ESign
ESign signs an IPA; it does not inject a tweak into an unmodified App Store IPA by itself.
A compatible, legitimately modified/decrypted test IPA and a proper tweak-injection/package workflow are required. Do not install unknown modified Roblox IPAs or share account credentials.
