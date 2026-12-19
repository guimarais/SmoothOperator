## Why

Pause automatic native release builds while the browser edition is prepared for release.

## What Changes

- Disable automatic native release builds and publication by default, with an explicit repository variable to resume them.
- Keep PR tests and manually requested development builds available.
- Document the temporary release policy.

## Capabilities

### Modified Capabilities

- `native-build-ci`: Gate automatic native release builds and publishing until explicitly re-enabled.

## Impact

Change ID `pause-native-releases`, branch `chore/pause-native-releases`, targeting `development`. Updates the native release workflow and delivery documentation. Builds on the `mobile-builds` change; browser deployment remains independent.
