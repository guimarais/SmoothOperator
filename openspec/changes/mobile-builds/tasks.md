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

## 4. GitHub Actions

- [x] 4.1 Specify pull-request testing, individual and full development artifacts, and automatic multi-platform release behavior.
- [x] 4.2 Implement the shared development workflow with automated tests and Ubuntu/Linux, Windows, Android and macOS/iOS builds.
- [x] 4.3 Implement the automatic merged-PR release workflow with release signing, version metadata and GitHub Release assets.
- [x] 4.4 Document the repository variable, optional debug key, signing secrets, triggers and artifact installation paths.
- [ ] 4.5 Run the development workflows on hosted GitHub runners and verify all downloadable artifacts.
- [ ] 4.6 Provision release signing credentials and verify the signed Android and iOS artifacts and an automatically versioned GitHub Release.
- [x] 4.7 Add separate manual Linux, Windows, Android and iOS triggers.
- [x] 4.8 Implement exact 0.01 version increments from 0.1, with version reuse on release retries.
- [x] 4.9 Run only tests on PRs and trigger development builds manually, reserving automatic platform builds for merged main releases.

## Verification

- Android debug APK exported with Godot 4.5.1 and SDK Build Tools 35.0.0. Signature, APK alignment, package metadata and ARM64 native code verified.
- All eleven Godot headless test scripts passed, including mobile lifecycle checkpoint and restore. Linux and Windows release exports passed, and the Linux executable launched headlessly.
- Inspected the operating screen at a reduced landscape window size. Physical Android/iOS device verification and store release signing remain pending. No Android device was attached during the initial build.

- Both GitHub Actions workflows passed actionlint and Bash syntax checks, and the export metadata regression test passed. The release publication gate was checked with complete and incomplete artifact sets.
- Locally verified the release APK and Gradle AAB with test signing and JDK 17, including the APK signature and tag-derived version metadata. Generated the development and release iOS Xcode projects and checked the team, build number, and manual provisioning settings. macOS/Xcode compilation, real distribution signing, and hosted workflow runs remain pending.
- All eleven Godot tests passed after the trigger changes. Individual platform workflow routing and main-PR build routing were checked, and version allocation tests cover the initial `v0.1`, subsequent increments, the rollover to `v1.00`, and release retries. A local APK exported with version name `0.1` and build number `10` and verified its signature. GitHub documents `concurrency.queue: max`; actionlint 1.7.12 does not yet recognize that key, so its specific diagnostic was excluded while validating the other workflow syntax. Hosted validation remains pending.
- The development PR #7 hosted Godot tests passed. The trigger policy was subsequently revised so PRs run tests only, development builds run manually, and merged main PRs trigger automatic releases.
