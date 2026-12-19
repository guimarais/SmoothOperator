## 1. Export configuration

- [x] 1.1 Configure matching Godot export templates and Android and iOS export presets with application metadata and icons.
- [x] 1.2 Document Android and macOS/Xcode setup, signing configuration and reproducible export commands.
- [x] 1.3 Produce and verify an ARM64 Android debug APK.
- [ ] 1.4 Export an iOS Xcode project for a signed device build on macOS.
- [ ] 1.5 Verify release AAB export and iOS archive generation using configured signing credentials.

## 2. Mobile play

- [x] 2.1 Audit and implement touch access for plant controls, challenges, pause, menus, settings, education and career screens.
- [x] 2.2 Add landscape safe-area fitting, touch-specific labels and larger adjustment targets.
- [ ] 2.3 Refine layout and control sizes using physical phone and tablet playtests.
- [x] 2.4 Pause, checkpoint and suspend audio on backgrounding. Resume safely after returning or relaunching.
- [ ] 2.5 Verify on physical Android and iOS devices, including a complete shift, handover, challenge, progression, settings, keyboard text entry and interruption recovery.
- [ ] 2.6 Record tested devices, OS versions and performance and establish the supported mobile device baseline.

## 3. Verification and delivery

- [x] 3.1 Run existing Godot tests and Linux and Windows export smoke checks.
- [x] 3.2 Run `git diff --check` and `openspec validate mobile-builds --strict` before integration.
- [x] 3.3 Update the README with mobile build and installation instructions.
- [ ] 3.4 Prepare the implementation PR targeting `development` with physical-device verification.

## Verification

- Android debug APK exported with Godot 4.5.1 and SDK Build Tools 35.0.0. Signature, APK alignment, package metadata and ARM64 native code verified.
- All eleven Godot headless test scripts passed, including mobile lifecycle checkpoint and restore. Linux and Windows release exports passed, and the Linux executable launched headlessly.
- Inspected the operating screen at a reduced landscape window size. Physical Android/iOS device verification and store release signing remain pending. No Android device was attached during the initial build.
