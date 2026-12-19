## Why

Smooth Operator can reach players on Android and iOS through the existing Godot game. The pixel art plant already accepts taps on role-card regions, making mobile play a natural extension of the current control scheme.

## What Changes

- Add Android and iOS export presets to the existing Godot project.
- Adapt the plant view, menus, operating challenges and progression screens for touch on landscape phones and tablets.
- Preserve the current shift and career when mobile play is interrupted.
- Document repeatable device builds and provide store-ready build paths.
- Automate each native platform individually, build all platforms for PRs targeting main, and release merged main PRs with automatic version increments of 0.01 starting at 0.1.

## Capabilities

### New Capabilities

- `mobile-play`: Install and play the pixel art edition on Android and iOS, including touch controls and mobile app lifecycle behavior.
- `native-build-ci`: Test, build and distribute Linux, Windows, Android and iOS versions from the same commit using GitHub Actions.

### Modified Capabilities

None.

## Impact

- Change ID `mobile-builds`, specification branch `docs/mobile-builds`, implementation branch `feature/mobile-builds`, targeting `development`.
- Builds on the `pixel-art-career` change and its existing GDScript game in `desktop/`.
- Affects export presets, presentation, input, and persistence. Android needs a configured Android build toolchain. iOS needs macOS, Xcode and Apple signing configuration.
