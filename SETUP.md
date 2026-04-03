# DeskKit Setup Guide

Complete setup instructions for building and running DeskKit in Xcode.

## Prerequisites

- macOS 13.0 or later
- Xcode 14.0 or later
- Swift 5.9+

## Project Setup

### 1. Create New Xcode Project

1. Open Xcode
2. Select **File → New → Project**
3. Choose **macOS → App**
4. Configure project:
   - **Product Name:** DeskKit
   - **Team:** Your development team
   - **Organization Identifier:** nl.newlin
   - **Bundle Identifier:** nl.newlin.deskkit
   - **Interface:** SwiftUI
   - **Language:** Swift
   - **Deployment Target:** macOS 13.0

### 2. Replace Generated Files

Delete the auto-generated files and copy the DeskKit source files:

```bash
# In your Xcode project directory
rm -rf DeskKit/*.swift
cp -r /root/projects/deskkit/DeskKit/* DeskKit/
```

Or manually drag and drop these files into your Xcode project:
- `DeskKitApp.swift`
- `DrumSound.swift`
- `Sources/TapDetector.swift`
- `Sources/SoundGenerator.swift`
- `Views/MenuBarView.swift`

### 3. Add Entitlements File

1. In Xcode, select your project in the navigator
2. Select the **DeskKit** target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability** and add **Audio Input**
5. Or manually add the `DeskKit.entitlements` file to your project

### 4. Configure Info.plist

The `Info.plist` is already configured with:
- Microphone usage description
- Menu bar only mode (LSUIElement)
- Bundle identifier

Xcode should automatically detect it. If not, add it manually to your project.

### 5. Project Structure

Your project should look like this:

```
DeskKit/
├── DeskKitApp.swift
├── DrumSound.swift
├── Sources/
│   ├── TapDetector.swift
│   └── SoundGenerator.swift
├── Views/
│   └── MenuBarView.swift
├── DeskKit.entitlements
└── Info.plist
```

### 6. Build Settings

Verify these settings in Xcode:
- **Deployment Target:** macOS 13.0
- **Swift Language Version:** Swift 5.9+
- **Code Signing:** Enabled with your development team

## Build & Run

1. Select **Product → Build** (⌘B) to compile
2. Fix any build errors (there shouldn't be any!)
3. Select **Product → Run** (⌘R) to launch

DeskKit will appear in your menu bar as 🥁

## First Run

1. Click the 🥁 icon in the menu bar
2. Click **Start Listening**
3. macOS will prompt for microphone permission — click **OK**
4. Tap your desk to trigger drum sounds!

## Usage

- **Sensitivity:** Adjust how easily taps are detected
- **Kit:** Choose drum sound character (Rock/Jazz/Electronic)
- **Patterns:**
  - Soft tap → Hi-hat
  - Hard tap → Kick drum
  - Double tap → Snare
  - Triple tap → Snare roll

## Troubleshooting

**No sound?**
- Check system audio output isn't muted
- Verify microphone is working in System Settings

**Not detecting taps?**
- Increase sensitivity slider
- Tap harder or closer to the microphone
- Check microphone permission in System Settings → Privacy & Security → Microphone

**Build errors?**
- Clean build folder: **Product → Clean Build Folder** (⇧⌘K)
- Verify deployment target is macOS 13.0+
- Check entitlements file is properly added

## Development

The app uses:
- **AVAudioEngine** for real-time audio monitoring
- **SwiftUI** for the menu bar interface
- **Programmatic sound synthesis** (no sample files needed)

Feel free to tweak:
- Sound synthesis algorithms in `SoundGenerator.swift`
- Pattern recognition logic in `TapDetector.swift`
- UI design in `MenuBarView.swift`

Enjoy drumming on your desk! 🥁
