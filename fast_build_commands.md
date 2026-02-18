# Fast APK Build Commands

## For Development (Fastest)
```bash
# Build for specific architecture only (arm64 for most modern devices)
flutter build apk --target-platform android-arm64

# Build debug APK (much faster than release)
flutter build apk --debug

# Build with tree-shaking disabled (faster compilation)
flutter build apk --no-tree-shake-icons
```

## For Testing (Medium Speed)
```bash
# Build split APKs (smaller, faster)
flutter build apk --split-per-abi

# Build profile mode (optimized but with some debugging)
flutter build apk --profile
```

## For Release (Slower but Optimized)
```bash
# Standard release build
flutter build apk --release

# Obfuscated release build
flutter build apk --release --obfuscate --split-debug-info=build/debug-info
```

## Speed Up Tips:
1. Use `flutter build apk --target-platform android-arm64` for 80% of devices
2. Enable Gradle daemon and parallel builds (already configured)
3. Use `--debug` flag during development
4. Clean build only when necessary: `flutter clean`
5. Use `flutter run` for development instead of building APK each time

## Recommended Development Workflow:
1. Use `flutter run` for testing on device/emulator
2. Build APK only when you need to share: `flutter build apk --target-platform android-arm64`
3. Build release APK only for final distribution