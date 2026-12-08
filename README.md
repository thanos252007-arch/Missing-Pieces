# Missing Pieces 🧩

**Every Piece Finds Its Place.**

Missing Pieces is a relaxing, nature-inspired jigsaw puzzle game built with Flutter. It includes 50 progressive levels, photo imports, daily play, hints, coins, timers, and saved progress.

## Current implementation

- 50 unlockable levels with gradually increasing grid sizes (2×2 through 14×14).
- Drag-and-drop tile placement with automatic correct-slot snapping.
- Rotation challenge introduced in later levels.
- Nature image gallery (network-loaded sample photos).
- Import a photo from the device gallery and play it as a puzzle.
- Daily puzzle, hints, timer, completion rewards, and local progress saving.
- Calm forest-inspired interface with responsive layouts.

> This repository contains the Flutter application source. Android platform scaffolding is generated locally with Flutter (instructions below). AdMob and Play Billing dependencies are included, but live monetization is intentionally not enabled until real app IDs and Play Console product IDs are configured.

## Run locally

1. Install Flutter stable and Android Studio.
2. Clone this repository.
3. From the repository root run:

   `flutter create --platforms=android .`

4. Fetch packages and run:

   `flutter pub get`

   `flutter run`

If Flutter asks to overwrite project files, keep the existing `lib/`, `pubspec.yaml`, and `README.md`. The command creates the Android runner project.

## Photo access

The game uses Android's system photo picker through `image_picker`; it does not need broad storage permission. Players can select a photo and immediately start a custom puzzle.

## Monetization release checklist

Before enabling ads or purchases:
- Create an AdMob app and replace the test/placeholder IDs with your own production IDs.
- Add the AdMob application ID metadata to `android/app/src/main/AndroidManifest.xml`.
- Configure Google Play Billing products (for example, `missing_pieces_remove_ads` and premium image packs).
- Implement and verify purchase entitlement restoration.
- Use test ads and license testers first; never click live ads during testing.
- Publish a privacy policy and complete the Play Console Data safety and ads declarations.

## Important production work still required

- Bundle licensed nature images for true offline built-in play (the current sample gallery streams images).
- Replace sample art with owned/licensed assets and confirm commercial-use rights.
- Complete device testing, accessibility review, crash testing, store screenshots, privacy policy, and Play Console declarations.
- Configure real AdMob and Play Billing IDs and test on internal/closed tracks.

## Project

- App: Missing Pieces
- Platform: Android first
- Framework: Flutter / Dart
- Tagline: Every Piece Finds Its Place.
