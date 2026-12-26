# narrative_data_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# NarrativeApp

## Installing

Each release on GitHub (Releases, latest version, Assets) has:

- `app-release.apk` for Android: open it on the phone to install it. Later
  versions install from the app itself (Settings → Check for Updates).

Releases are Android only. An iPhone build can still be made by hand
(Actions → **Build iOS** → Run workflow); it has to be signed with your own
Apple ID when you install it, which works without a Mac. See
[docs/INSTALL_IPHONE.md](docs/INSTALL_IPHONE.md).

## Settings

- **Fight speed** (Settings, Fights): one row, Slow / Normal / Fast / Faster 2x
  / Fastest 4x. It replaces the three older rows (Dice speed, Action pace,
  Animation speed); a player's old choices are carried to the nearest speed
  (a dice speed of 2x or 4x gives Faster or Fastest, else the old action pace
  gives Slow, Normal or Fast) and nothing is lost from the saved settings.
