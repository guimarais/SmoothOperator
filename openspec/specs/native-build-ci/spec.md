# native-build-ci Specification

## Purpose
Define the environment requirements for reliable native build automation.
## Requirements
### Requirement: Locate Android SDK command-line tools from the SDK root
The Android development and release build SHALL invoke the SDK manager under the configured Android SDK root without requiring its directory on PATH.

#### Scenario: Command-line tools are absent from PATH
- **GIVEN** the SDK manager exists under the configured Android SDK root and is absent from PATH
- **WHEN** the Android workflow configures its SDK
- **THEN** it installs the required packages and configures Godot with that SDK root

