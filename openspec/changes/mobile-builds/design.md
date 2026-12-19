## Context

The game uses Godot 4.5.1, GDScript and the GL Compatibility renderer. Its reference viewport is 1280 × 720, with touch-to-mouse emulation already enabled. The existing export presets target Linux and Windows. Several controls and overlays have fixed pixel positions, and some display keyboard shortcuts, so a mobile export requires device testing and presentation work.

## Goals

- Share the simulation, career, modes, assets and save format across all native platforms.
- Make it possible to play a complete shift and manage a career by touch in landscape orientation.
- Support local device installation and establish repeatable release exports.

## Decisions

### Use the existing Godot project

Add mobile presets alongside the current desktop presets. Keep the GL Compatibility renderer initially and verify the rendering and audio on physical devices. Use the export templates matching the project’s Godot version.

- Android: configure OpenJDK 17 and the Godot 4.5 Android SDK toolchain. Export an installable APK for testing and a release-signed Android App Bundle (AAB) for Google Play.
- iOS: use a macOS computer or runner with Xcode to produce the Xcode project, install a signed build on an iPhone or iPad, and prepare a signed archive for TestFlight or App Store distribution. The team ID and bundle identifier must be supplied for export. Godot 4.5 does not support iOS simulator exports, so verify on a physical device.
- Use externally configured signing credentials for release builds. Document the required SDK versions and signing variables, and verify marketplace requirements when preparing a release.

References: [Godot 4.5 Android export](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html) and [Godot 4.5 iOS export](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_ios.html).

### Make landscape touch play comfortable

Reuse the role-card regions and existing actions. Provide a visible touch pause control and a touch path for every keyboard-triggered essential action. Adapt layout and tap targets to keep essential information readable at phone scale, including on wider displays and around device safe areas. Use contextual overlays or panel reflow where the whole desktop arrangement becomes too small to operate. Preserve the plant's pixel art and existing desktop shortcuts.

### Preserve play across interruptions

Use the existing local `user://` saves and settings. On backgrounding, pause an active shift, checkpoint its state including any pending challenges, and suspend audio. Restore the saved shift safely after operating-system termination and require an explicit resume. Use the existing save boundaries for completed transactions so restarting cannot duplicate purchases or shift earnings.

## Open Questions

- The minimum supported OS versions and device performance targets will be set after the first physical-device playtests.
- The initial shared identifier is `com.guimarais.smoothoperator`. Confirm ownership and the Apple signing team before release provisioning.
- Store submission and publication are separate release steps.
