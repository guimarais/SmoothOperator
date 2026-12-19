## ADDED Requirements

### Requirement: Automatically test and build development versions
The repository SHALL run its Godot tests on pull requests targeting development or main and SHALL generate Linux, Windows, Android and iOS artifacts on pushes to development, pull requests targeting main, and manually initiated full development builds. Each platform SHALL also have a separate manually triggered workflow.

#### Scenario: Check a pull request
- **WHEN** a pull request targeting development or main is opened or updated
- **THEN** GitHub Actions imports the project with the pinned Godot version and runs the existing test scripts
- **AND** a test failure fails the check without requiring release signing secrets

#### Scenario: Build a release candidate on a main PR
- **WHEN** a pull request targeting main is opened or updated and the tests pass
- **THEN** all four platforms build the next proposed release version as downloadable workflow artifacts
- **AND** the proposed version is not consumed by opening or updating the pull request

#### Scenario: Run one platform manually
- **WHEN** the maintainer selects the Linux, Windows, Android or iOS workflow in GitHub Actions and runs it against a branch
- **THEN** the tests run and only the selected platform is built
- **AND** the selected platform artifacts are available without needing release signing credentials

#### Scenario: Download development builds
- **WHEN** a build runs for a push to development or a manual full development run and its tests pass
- **THEN** GitHub Actions exports a Linux executable archive, Windows executable, and Android debug APK using the shared project
- **AND** a macOS runner produces an iOS Xcode project and an unsigned device app
- **AND** the outputs are downloadable workflow artifacts for that commit

### Requirement: Automatically version and publish native releases
A merged pull request to main SHALL trigger a repeatable, tested release build of all four native platforms and publish a new versioned GitHub Release. Release versions SHALL start at `0.1` and advance by exactly `0.01` for each successful new release.

#### Scenario: Publish a successful version
- **GIVEN** a pull request has merged into main and the required signing credentials are configured
- **WHEN** the release tests and platform exports succeed
- **THEN** GitHub Actions creates the next version tag on the merge commit and publishes the Linux archive, Windows executable, release-signed Android APK and AAB, and signed iOS IPA to the corresponding GitHub Release
- **AND** native project version metadata and mobile build numbers correspond to that version

#### Scenario: Advance versions predictably
- **GIVEN** no previous release exists
- **WHEN** the first merged main PR is successfully released
- **THEN** its version tag is `v0.1`
- **AND** subsequent successful releases use `v0.11`, `v0.12`, and further exact increments of 0.01

#### Scenario: Rebuild a released commit
- **GIVEN** a main merge commit already has its release version tag
- **WHEN** its release workflow is retried
- **THEN** the workflow reuses that version instead of allocating a new one

#### Scenario: Prevent an incomplete release
- **WHEN** a test or build fails or a required signing credential is missing
- **THEN** the release workflow fails without publishing a partial release or consuming a new version
- **AND** the failure is visible in the workflow logs

#### Scenario: Ignore a direct main push
- **WHEN** a main push is not associated with a merged pull request
- **THEN** it does not allocate or publish a release version

#### Scenario: Protect distribution credentials
- **WHEN** a pull-request or development build runs
- **THEN** release signing credentials are not used in that build
- **AND** signing files are kept out of the repository and downloadable artifacts
