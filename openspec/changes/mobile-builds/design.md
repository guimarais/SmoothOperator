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

### Automate development builds and releases

Use GitHub Actions with shared build jobs and four independent manual workflow entries, one each for Linux, Windows, Android and iOS. Pin Godot 4.5.1 and verify the downloadable editor and template archives. Run the existing tests on PRs targeting development or main. Only manual full development runs generate all four platform artifacts. PRs run tests only, and pushes or merges into development do not start platform builds. An individual manual run executes the tests and only its selected platform build.

Ubuntu runs tests and independently exports Linux, Windows and Android using the shared presets. macOS with Xcode exports the iOS project and builds an unsigned device app for development. An Apple Team ID may be configured as a repository variable; an unsigned development project can use a placeholder team until signing is provisioned. The iOS project accompanies the unsigned app so a developer can configure signing for a device build.

Use decimal versions in hundredths. The initial candidate is `0.1`, followed by `0.11`, `0.12`, and so on. Compute the next available version from existing release tags using integers to avoid floating-point rounding. A PR targeting main runs tests without building platform artifacts or creating a tag. After a successful merge to main, the release workflow verifies the associated PR, allocates a version, builds all four native platforms, and creates the corresponding tag and GitHub Release only when every required build succeeds. Main release runs are queued sequentially to allocate unique versions. Rerunning the same tagged commit reuses its version. Direct pushes without a merged main PR do not allocate a release version.

All binaries carry the release version through the Godot project configuration. The Android version uses the decimal string and both mobile build numbers use its integer hundredths value. The iOS marketing version has the required three components, so `0.1` is represented as `0.1.0`. Mobile distribution credentials are supplied through GitHub Actions secrets and are used only by the merged-PR release workflow. GitHub Release publication is independent of Google Play and App Store submission.

Use the existing debug APK preset for development. The optional repository debug keystore secret keeps Android test builds update-compatible. If omitted, the runner uses a fresh test key. The release signature is required for tagged releases and is never substituted with the debug key. Apple signing uses an App Store distribution certificate and provisioning profile in a temporary macOS keychain.

## Open Questions

- The minimum supported OS versions and device performance targets will be set after the first physical-device playtests.
- The initial shared identifier is `com.guimarais.smoothoperator`. Confirm ownership and the Apple signing team before release provisioning.
- Store submission and publication are separate release steps.
