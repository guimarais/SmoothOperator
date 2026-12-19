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
godot --headless --path desktop --export-release 'Android Play Store' build/SmoothOperator.aab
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
