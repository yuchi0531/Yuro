# Yuro

[日本語](README.md) [中文说明](README_cn.md)

A third-party (unofficial) asmr.one client built with Flutter.

The app display name is **Yuro**, the Flutter package name is **asmrapp**, and it connects to asm.one (site: https://asmr.one , API: https://api.asmr.one/api).

## Project Overview

Yuro is designed to provide a smooth and enjoyable ASMR listening experience with beautiful animations and a modern user interface.

## Fork & Changes

This repository is a GitHub fork of [asmroneapp/Yuro](https://github.com/asmroneapp/Yuro) and the current location is [yuchi0531/Yuro](https://github.com/yuchi0531/Yuro). It is a **third-party (unofficial)** client for asmr.one and is not affiliated with the official service.

Main changes relative to upstream:

- Japanese UI localization plus ja/en localization
- Material 3 / Dynamic Color / manual theme color
- Settings screen
- Playback speed and sleep timer
- Search and playback history
- NG filter
- Playlist CRUD
- Prefetch (cache) of all audio tracks in a work
- ±15 second seek from the notification
- Tablet / wide-screen layout
- A-B repeat
- User-friendly API error messages
- Android 16 notification permission handling
- Recommend tab icon change

## Development Guidelines

We maintain a comprehensive set of development guidelines to ensure code quality and consistency:
- [Development Guidelines](docs/guidelines_en.md)

## Project Structure

<pre>
lib/
├── core/                 # Core functionality
├── data/                # Data layer
├── domain/              # Domain layer
├── presentation/        # Presentation layer
└── common/             # Common functionality
</pre>

## Getting Started

1. Clone the repository
```bash
git clone https://github.com/yuchi0531/Yuro.git
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
flutter run
```

## Features

- Modern UI design
- Smooth animations
- Stable background playback
- Comprehensive smart caching
  - Image caching: faster cover loading, no repeated fetches
  - Subtitle local caching: fast subtitle matching and loading
  - Audio file caching: fewer repeated downloads, saves bandwidth
  - Prefetch (cache) all audio tracks in a work: pre-cache an entire work's audio for offline use. Note: this is a cache, not a permanent save; the system may clear it, so full offline playback cannot be guaranteed.
- Reduces server load
  - Smart cache strategy for efficient resource use
  - Lazy loading avoids unnecessary requests
  - Reasonable cache cleanup balances local storage
- ASMR playback control
  - Playback speed
  - Sleep timer
  - A-B repeat
  - ±15 second seek from the notification
- Playlist management (CRUD)
- Search functionality
- Search and playback history
- Favorites collection
- NG filter (hide works by keyword)
- Japanese / English localization (ja/en)
- Material 3 / Dynamic Color / manual theme color
- Tablet / wide-screen layout
- User-friendly API error messages
- Android 16 notification permission handling

## Build & Signing

Build release artifacts:
```bash
flutter build apk --release
flutter build appbundle --release
```

Signing is loaded from `android/key.properties`, which Gradle reads in `android/app/build.gradle`. It is ignored by `.gitignore` and must not be committed.

> **Note**: The current `android/key.properties` points to Android's default **debug keystore** (`androiddebugkey` / `debug.keystore`). As a result, `flutter build apk --release` produces a package signed with the debug key, which **cannot be used for a public release**. Before publishing, replace it with your own **Release/Upload keystore**:
>
> 1. Generate an upload keystore with `keytool` (or use an existing production key).
> 2. Update `storeFile`, `storePassword`, `keyPassword`, and `keyAlias` in `android/key.properties` to the production values.
> 3. Place key files such as `android/app/upload-keystore.jks` appropriately and ensure they are ignored by `.gitignore`.
> 4. Re-run `flutter build apk --release` / `flutter build appbundle --release` and verify the signing fingerprint.

## Contributing

Please read our [Development Guidelines](docs/guidelines_en.md) before making a contribution.

## License

This project is licensed under the Creative Commons Attribution-NonCommercial-ShareAlike License (CC BY-NC-SA) - see the [LICENSE](LICENSE) file for details. This license allows others to remix, tweak, and build upon your work non-commercially, as long as they credit you and license their new creations under the identical terms.

This project is forked from [asmroneapp/Yuro](https://github.com/asmroneapp/Yuro) as an unofficial third-party client. Attribution and license terms follow the upstream repository; see its LICENSE for details.