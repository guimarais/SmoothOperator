## ADDED Requirements

### Requirement: Native mobile builds
The pixel art edition SHALL provide Android and iOS builds exported from the shared Godot project.

#### Scenario: Install on Android
- **GIVEN** a supported Android device
- **WHEN** the player installs and launches the game's APK
- **THEN** the main screen opens and the player can start a game without the Godot editor

#### Scenario: Install on iOS
- **GIVEN** a supported iPhone or iPad and a correctly signed iOS build
- **WHEN** the player installs and launches the game
- **THEN** the main screen opens and the player can start a game without a desktop computer

#### Scenario: Prepare mobile release artifacts
- **WHEN** the maintainer configures the respective platform toolchains and release signing
- **THEN** the Android preset produces an AAB and the iOS preset produces a project that Xcode can archive for distribution

### Requirement: Play by touch in landscape
Mobile players SHALL be able to access and operate every available game mode and career action using touch alone. The interface SHALL remain readable and operable in landscape on supported phone and tablet displays.

#### Scenario: Operate a plant by touch
- **GIVEN** a mobile player begins a shift
- **WHEN** they select equipment, adjust output using role-card regions or resolve an operating challenge
- **THEN** each touch action has the same gameplay effect as its desktop equivalent
- **AND** the active shift can be paused and resumed with on-screen controls

#### Scenario: Manage a career by touch
- **WHEN** a mobile player completes a shift and reaches handover
- **THEN** they can read the report, make available purchases, manage personnel, enter a station name and continue to the next shift using touch

#### Scenario: Fit a landscape device
- **WHEN** the game is launched on supported landscape phones and tablets with different aspect ratios and safe areas
- **THEN** critical gauges, text and actionable controls remain legible, reachable and within the safe display area
- **AND** the player can perform neighboring actions without accidental activation caused by undersized touch targets

### Requirement: Suspend and restore mobile sessions
The game SHALL preserve active play across mobile app interruptions and persist completed progression and settings locally.

#### Scenario: Return after backgrounding
- **GIVEN** a shift is underway with an operating challenge in progress
- **WHEN** the player backgrounds the game and later returns
- **THEN** elapsed shift time and the challenge state are preserved, simulation and financial accounting have not advanced, and gameplay resumes only after confirmation

#### Scenario: Relaunch after termination
- **GIVEN** the game has saved a shift or completed transaction
- **WHEN** the operating system terminates the app and the player relaunches it
- **THEN** the saved game is available with its career progress, local settings, and saved shift state
- **AND** restoring the session neither repeats the transaction nor advances the shift while the app was closed
