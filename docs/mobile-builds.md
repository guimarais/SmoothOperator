# Mobile builds

The shared Godot 4.5.1 project in `desktop/` exports to landscape Android and iOS devices. Mobile uses the existing plant controls, game modes and local save files. The initial package and bundle identifier is `com.guimarais.smoothoperator`. Confirm ownership and signing before distributing a release.

## Android test APK

1. Install Godot 4.5.1 and its matching export templates (Editor > Manage Export Templates).
2. Install OpenJDK 17 and Android Studio or the Android command-line tools. Install Platform Tools, Build Tools 35.0.0, Android SDK Platform 35, command-line tools, CMake 3.10.2.4988404 and NDK 28.1.13356709 as described in the [Godot Android export guide](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html). The debug APK can use the prebuilt template without Gradle.
3. Set Java SDK Path and Android SDK Path in Godot Editor Settings > Export > Android. Godot can use the standard local debug keystore.
4. From the repository root, export the debug build and install it on an ARM64 Android device with USB debugging enabled:

```sh
mkdir -p desktop/build
godot --headless --path desktop --export-debug Android build/SmoothOperator.apk
adb install -r desktop/build/SmoothOperator.apk
```

The `Android` preset uses the prebuilt APK template and targets ARM64. The debug key must remain consistent between test updates to preserve the installed app and its saves. For the initial development build, its local key is stored at `desktop/build/android-debug.keystore`. Select that key in Godot Editor Settings when rebuilding this APK (debug alias `androiddebugkey`, default debug password `android`).

## Google Play release

Use the `Android Play Store` preset for a Gradle-built AAB. Configure the release signer through `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` and `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`, or enter them in Godot's export dialog. Check the current Play target SDK and signing requirements before publishing. Install the Android build template via Project > Install Android Build Template if required by the editor.

```sh
godot --headless --path desktop --install-android-build-template --export-release 'Android Play Store' build/SmoothOperator.aab
```

Keep private keys and generated packages out of Git.

## iOS

On macOS, install Godot 4.5.1, the matching export templates and Xcode. Open the iOS preset in Project > Export and set the Apple Team ID for the app's bundle identifier. Use Xcode to configure signing for the appropriate development or distribution account.

```sh
mkdir -p desktop/build/ios
godot --headless --path desktop --export-debug iOS build/ios/SmoothOperator.ipa
```

The preset exports the Xcode project with project-only mode enabled. Open `desktop/build/ios/SmoothOperator.xcodeproj`, choose a connected iPhone or iPad, and run it. For distribution, select the appropriate release configuration and use Xcode's Archive and Organizer workflow. See [Godot's iOS export guide](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_ios.html).

## Device playtest

Test supported phones and tablets in landscape. Verify the main menu, touch controls and pause, a full shift including an operating challenge, handover purchases and personnel, station name entry, education and settings. Background the app during a challenge, reopen it, and confirm the shift resumes only after selecting Resume. Repeat after OS termination and check that completed purchases and earnings remain consistent.

Check text, touch targets, system bars and cutouts on each device. The device and OS support baseline remains pending this test.

## Automated builds and releases

The [Development builds workflow](../.github/workflows/development.yml) runs all Godot tests and the CI export-metadata check for pull requests targeting `development` or `main`. Pull requests run the tests only. A manual full development run exports all four platforms from the same commit. Merges or pushes to `development` do not start platform builds.

Under **Actions**, each platform also has its own **Run workflow** button. Select the workflow and the branch to build only that platform. GitHub makes manual workflow triggers available once their workflow files are on the repository's default branch.

| Workflow | Artifact | Contents |
| --- | --- | --- |
| [Build Linux](../.github/workflows/build-linux.yml) | `linux` | Linux executable in a `.tar.gz` archive |
| [Build Windows](../.github/workflows/build-windows.yml) | `windows` | Windows `.exe` |
| [Build Android](../.github/workflows/build-android.yml) | `android` | ARM64 debug Android `.apk` |
| [Build iOS](../.github/workflows/build-ios.yml) | `ios` | Xcode project and unsigned iOS `.app` archives |

Find results under the selected workflow run's **Artifacts** section.

The unsigned iOS output can be built for an iPhone or iPad after opening its project and choosing a valid Apple signing team. A development CI run can export the project with a placeholder Team ID if the repository has no Apple team configured.

The CI build uses the precompiled Android engine libraries and JDK 17, SDK Platform 35 and Build Tools 35.0.0.

The optional Actions secret `ANDROID_DEBUG_KEYSTORE_BASE64` uses a base64-encoded copy of the development debug keystore (alias `androiddebugkey`, password `android`), so subsequent development APKs can update an existing installation. Without it, each run creates a fresh debug key.

### Release configuration

Configure the following under GitHub **Settings > Secrets and variables > Actions** before enabling native releases. The workflows require actual distribution credentials for release builds.

| Kind | Name | Value |
| --- | --- | --- |
| Variable | `APPLE_TEAM_ID` | Ten-character Apple Developer Team ID |
| Secret | `ANDROID_RELEASE_KEYSTORE_BASE64` | Base64-encoded Android release keystore |
| Secret | `ANDROID_RELEASE_KEY_ALIAS` | Release key alias |
| Secret | `ANDROID_RELEASE_KEYSTORE_PASSWORD` | Release keystore/key password |
| Secret | `APPLE_CERTIFICATE_BASE64` | Base64-encoded Apple Distribution `.p12` certificate and private key |
| Secret | `APPLE_CERTIFICATE_PASSWORD` | Password for the `.p12` file |
| Secret | `APPLE_PROVISIONING_PROFILE_BASE64` | Base64-encoded iOS App Store distribution `.mobileprovision` profile matching the app bundle identifier |

Encode files directly into GitHub secrets without printing their contents in logs or saving them to the repository. The development workflows use none of the release secrets, and the release build imports signing material only into its isolated runners.

Automatic native releases are paused by default. To resume them, set the repository variable `ENABLE_NATIVE_RELEASES` to `true` under **Settings > Secrets and variables > Actions > Variables** after configuring release credentials. When enabled, the [Release builds workflow](../.github/workflows/release.yml) runs after a PR merges into `main`: it reruns the tests, builds all platforms, creates the version tag, and attaches all five files to the GitHub Release after the full build succeeds. Merges skipped while paused are not built retroactively; the next merged PR triggers a release. A direct push without a merged main PR does not create a release. A failed build does not publish or consume a version. The browser Pages deployment and manual development builds are independent of this setting.

The initial version is `0.1`; each successful new release increases it by `0.01` (`0.11`, `0.12`, …, `0.99`, `1.00`). PRs to `main` run tests without starting platform builds or publishing a version. Releases run sequentially, and retries of an already tagged commit reuse that version. The GitHub tag has a `v` prefix. For Android and iOS, the release build number is the integer number of hundredths (10, 11, 12, …). The Apple marketing version uses three components, for example `0.1.0` or `0.11.0`. Android and desktop builds use the release version as displayed.

- `SmoothOperator-linux-x86_64.tar.gz`
- `SmoothOperator-windows-x86_64.exe`
- `SmoothOperator-android-arm64.apk`
- `SmoothOperator-android.aab`
- `SmoothOperator-ios.ipa`

The signed iOS IPA is intended for App Store Connect or TestFlight submission. Google Play and App Store submission are separate steps. Check marketplace requirements before uploading a release.
