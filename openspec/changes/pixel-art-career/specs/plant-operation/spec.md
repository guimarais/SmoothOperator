## ADDED Requirements

### Requirement: Playable pixel art edition
The player SHALL be able to operate the plant in a separate pixel art edition while the original HTML game remains playable.

#### Scenario: Play on either desktop platform
- **GIVEN** a player on Linux or Windows without the Godot editor installed
- **WHEN** they launch the build for their operating system
- **THEN** they can start and complete a shift without opening a browser

#### Scenario: Read the plant while operating
- **WHEN** a player adjusts output
- **THEN** the animated pixel art cutaway shows the entire plant above the controls and the player can see equipment responses without changing screens

#### Scenario: Control electrical output
- **GIVEN** a shift is underway and the plant can supply more electricity
- **WHEN** the player adjusts the controls to increase output
- **THEN** the displayed electrical output rises and the player can compare it with grid demand

#### Scenario: Existing game remains accessible
- **WHEN** a player opens the existing HTML edition
- **THEN** they can play a shift without installing the pixel art edition

### Requirement: Hand over an online plant
Normal shifts SHALL carry actual output, controls and remaining fuel into the next shift, with startup and shutdown reserved for tutorials, outages and special contracts.

#### Scenario: Continue at the previous output
- **GIVEN** a normal shift ends online at 65% output
- **WHEN** the next shift starts without purchases or an intervening outage
- **THEN** output starts at 65%, fuel and controls carry over and no startup is required

### Requirement: Run a pausable three-minute shift
A normal shift SHALL last 180 seconds of active play and display upcoming demand. Pausing SHALL suspend simulation time and financial accounting.

#### Scenario: Pause and resume
- **GIVEN** a normal shift has 60 active seconds elapsed
- **WHEN** the player pauses for 30 real seconds and resumes
- **THEN** the shift still has 120 active seconds remaining and plant state, fuel and sales have not advanced during the pause

#### Scenario: See upcoming demand
- **GIVEN** the shift profile will change demand at the next scheduled interval
- **WHEN** the player checks the forecast before the change
- **THEN** the interface displays the upcoming demand and when it changes
