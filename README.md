# 🥁 DeskKit

**Turn your desk into a drum kit.**

DeskKit is a macOS menu bar app that listens to your microphone and plays drum sounds when you tap on your desk. Tap softly for a hi-hat, harder for a snare, hardest for a kick.

> Built for Apple Silicon Macs (M1/M2/M3/M4)

---

## Demo

*[Demo video coming soon]*

---

## Features

- 🎵 Real-time tap detection via microphone
- 🥁 Multiple drum kits (Rock, Jazz, Electronic)
- 🎚️ Adjustable sensitivity
- 🔇 Auto-mute when mic input is below threshold
- ⚡ Tiny menu bar footprint — always available
- 🔒 Microphone access stays local — no data sent anywhere

---

## How it works

DeskKit uses `AVAudioEngine` to monitor your microphone in real-time. When it detects a sharp percussive transient (a tap), it plays the corresponding drum sound based on impact intensity:

| Impact | Sound |
|--------|-------|
| Soft tap | Hi-hat 🎵 |
| Medium tap | Snare 🥁 |
| Hard tap | Kick 💥 |
| Very hard tap | Tom + Kick |

The detection algorithm uses onset detection with a configurable amplitude threshold and a 100ms cooldown to prevent double-triggers.

---

## Requirements

- macOS 13+ (Ventura or later)
- Apple Silicon Mac (M1 or newer)
- Microphone access

---

## Tech Stack

- Swift 5.9+
- SwiftUI (menu bar app)
- AVFoundation (audio engine + tap detection)
- AVAudioEngine (real-time audio processing)

---

## Project Structure

```
DeskKit/
├── DeskKitApp.swift          # App entry point, menu bar setup
├── Sources/
│   ├── TapDetector.swift     # Microphone + onset detection
│   ├── DrumKit.swift         # Sample loading + playback
│   └── AudioSession.swift    # Permission handling
├── Resources/
│   ├── Sounds/               # .wav drum samples (Rock, Jazz, Electronic)
│   └── Assets.xcassets       # App icons
└── Views/
    ├── MenuBarView.swift      # Main popover UI
    └── SettingsView.swift     # Sensitivity, kit selector
```

---

## Roadmap

- [x] Project setup
- [ ] Tap detection (AVAudioEngine onset detection)
- [ ] Drum sample loading (Rock kit)
- [ ] Menu bar UI (sensitivity slider + kit picker)
- [ ] Jazz + Electronic kits
- [ ] Haptic feedback via connected devices
- [ ] App Store release

---

## License

MIT

---

*Built by [Newlin](https://newlin.nl) — weekend project 🚀*
