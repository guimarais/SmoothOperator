## Why
The hosted Android build fails before export because `sdkmanager` is not on the runner's PATH even when the Android SDK is installed.

## What Changes
Invoke the SDK's command-line manager through the configured Android SDK path and exercise the actual workflow step with a simulated runner environment. Parent: `mobile-builds`; branch: `fix/android-sdkmanager-path`.

## Capabilities
### Modified Capabilities
- `native-build-ci`: Restore manual Android development builds without depending on runner PATH configuration.

## Impact
Android SDK setup in the shared development workflow and release export regression checks; no changes to signing or game behavior.
