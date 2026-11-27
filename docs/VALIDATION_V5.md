# Validation — v5

## Static validation performed
- Checked Dart delimiter balance across `lib/` and `test/`.
- Checked local Dart imports resolve to existing files.
- Checked repository interface methods are represented in the demo implementation.
- Removed obsolete Mock repository and old Android package entrypoint.
- Checked for stale references to the old package id and old app name/domain assumptions.
- Added domain/repository tests in addition to the widget smoke test.

## Runtime validation required
Flutter/Dart SDK is not available in the packaging environment. Before merging or releasing, run:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

The generated package intentionally omits machine-local `android/local.properties` and the stale `pubspec.lock`; `flutter pub get` will generate a lockfile matching the current dependencies.
