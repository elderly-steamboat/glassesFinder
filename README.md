# GlassesFinder

GlassesFinder is an iOS app for iPhone and iPad, written in Swift with UIKit.

> **Status:** early development. The project is set up (app target, unit tests, UI tests, app icon and ad hoc export), but the app does not have any features yet. Launching it shows one empty screen.

## Requirements

| | |
|---|---|
| Xcode | 26.5 or later |
| iOS deployment target | 26.5 |
| Swift | 5 |
| Devices | iPhone and iPad |
| Bundle ID | `com.ibrahim.glassesfinder` |

## Getting started

```bash
git clone git@github.com:elderly-steamboat/glassesFinder.git
cd glassesFinder
open GlassesFinder.xcodeproj
```

In Xcode, select the **GlassesFinder** scheme, pick a simulator or a connected device, and press **⌘R**.

To run on a physical device, open the **GlassesFinder** target, go to **Signing & Capabilities**, and choose your own team.

The project has no third-party dependencies, so there is nothing else to install.

## Project structure

```
GlassesFinder/
├── GlassesFinder/              App source
│   ├── AppDelegate.swift       App entry point (@main)
│   ├── SceneDelegate.swift     Window and scene lifecycle
│   ├── ViewController.swift    Main screen
│   ├── Base.lproj/
│   │   ├── Main.storyboard     Main UI
│   │   └── LaunchScreen.storyboard
│   ├── Assets.xcassets/        App icon and accent color
│   └── Info.plist
├── GlassesFinderTests/         Unit tests (Swift Testing)
├── GlassesFinderUITests/       UI tests (XCTest)
├── GlassesFinder.xcodeproj/    Xcode project and shared scheme
└── ExportOptions.plist         Settings for ad hoc export
```

## Running tests

In Xcode, press **⌘U**. From the command line:

```bash
xcodebuild test \
  -project GlassesFinder.xcodeproj \
  -scheme GlassesFinder \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

Change the simulator name to one installed on your Mac. `xcrun simctl list devices available` lists them.

## Building an ad hoc release

`ExportOptions.plist` exports a build signed for release testing with manual signing, the `Ad hoc Release` provisioning profile and an Apple Distribution certificate. You need that profile and certificate installed in your keychain.

```bash
# 1. Archive
xcodebuild archive \
  -project GlassesFinder.xcodeproj \
  -scheme GlassesFinder \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath build/GlassesFinder.xcarchive

# 2. Export the .ipa
xcodebuild -exportArchive \
  -archivePath build/GlassesFinder.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath build/export
```

The `.ipa` ends up in `build/export/`. The `build/` folder is in `.gitignore`.
