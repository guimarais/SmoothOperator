## ADDED Requirements

### Requirement: Automatically test and build development versions
The repository SHALL run its Godot tests on pull requests targeting development or main and SHALL generate Linux, Windows, Android and iOS artifacts on pushes to development and manually initiated development builds.

#### Scenario: Check a pull request
- **WHEN** a pull request targeting development or main is opened or updated
- **THEN** GitHub Actions imports the project with the pinned Godot version and runs the existing test scripts
- **AND** a test failure fails the check without requiring release signing secrets

#### Scenario: Download development builds
- **WHEN** a build runs for a push to development or a manual development run and its tests pass
- **THEN** GitHub Actions exports a Linux executable archive, Windows executable, and Android debug APK using the shared project
- **AND** a macOS runner produces an iOS Xcode project and an unsigned device app
- **AND** the outputs are downloadable workflow artifacts for that commit

### Requirement: Automatically publish tagged native releases
A stable version tag of the form `vMAJOR.MINOR.PATCH` on main SHALL trigger a repeatable, tested release build of all four native platforms and publish the resulting artifacts to a GitHub Release.

#### Scenario: Publish a successful version
- **GIVEN** a stable tag points to a commit on main and the required signing credentials are configured
- **WHEN** the release tests and platform exports succeed
- **THEN** GitHub Actions publishes the Linux archive, Windows executable, release-signed Android APK and AAB, and signed iOS IPA to the GitHub Release for that tag
- **AND** mobile version metadata corresponds to the tag and release workflow build number

#### Scenario: Prevent an incomplete release
- **WHEN** a release tag is outside main, a test or build fails, or a required signing credential is missing
- **THEN** the workflow fails without publishing a partial release
- **AND** the failure is visible in the workflow logs

#### Scenario: Protect distribution credentials
- **WHEN** a pull-request or development build runs
- **THEN** release signing credentials are not used in that build
- **AND** signing files are kept out of the repository and downloadable artifacts
