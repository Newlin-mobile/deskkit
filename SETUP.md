# DeskKit — Setup

## Prerequisites
```bash
brew install xcodegen
```

## Generate & Open
```bash
cd deskkit
xcodegen generate
open DeskKit.xcodeproj
```

## Build & Run
1. Select **DeskKit** scheme in Xcode
2. Set your Development Team in Signing & Capabilities
3. ⌘R to build and run
4. Grant microphone permission when prompted
5. 🥁 Tap your desk!

## Development notes
- `project.yml` is the source of truth — never edit `.xcodeproj` directly
- After adding new Swift files: run `xcodegen generate` again
- Entitlements + Info.plist properties are managed via `project.yml`

## File structure
```
project.yml                  ← XcodeGen config
DeskKit/
  DeskKitApp.swift           ← App entry point (MenuBarExtra)
  DrumSound.swift            ← Shared enum
  Sources/
    TapDetector.swift        ← Mic + tap pattern detection
    SoundGenerator.swift     ← Programmatic drum synthesis
  Views/
    MenuBarView.swift        ← Dark popover UI
  DeskKit.entitlements       ← Mic permission
  Info.plist                 ← App metadata
```
