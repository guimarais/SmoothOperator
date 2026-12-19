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

### Requirement: Show the main screen
The desktop game SHALL open on an animated main screen with Campaign, Free Play, Settings and Quit options.

#### Scenario: Choose a game mode
- **WHEN** the player launches the desktop game
- **THEN** the main screen displays the available game modes and allows the player to choose one

### Requirement: Show crew positions in the plant
The plant cutaway SHALL display interactive role cards positioned near the equipment or operating area associated with each role. Cards SHALL show relevant personnel, control mode and status.

#### Scenario: Select a role card
- **WHEN** the player opens a crew position card in the plant graphic
- **THEN** the player can inspect that role and its assigned employee and change delegation when permitted

### Requirement: Keep hands-on operation minimalist
The player SHALL carry out operating interactions directly in the plant view through compact contextual controls beside the corresponding equipment. Equipment needing attention SHALL display a pulsing icon that opens the contextual interaction. A shift SHALL display one primary objective, delivery of at least 90% of requested energy. Campaign event difficulty SHALL increase as the player progresses.

#### Scenario: Interact with equipment
- **WHEN** a component needs the player's attention
- **THEN** interacting with the visible component presents the relevant action within the plant view

#### Scenario: Prioritize simultaneous events
- **GIVEN** two components need attention in the same shift
- **WHEN** the player chooses which action to address first
- **THEN** the plant continues simulating and the outcome reflects that choice

### Requirement: Prototype brief operating challenges
Timing, visual pattern and diagnosis challenges SHALL be prototyped as short contextual interactions. Challenges SHALL support Perfect, Successful and Failed outcomes with proportional effects on equipment or plant performance. Skilled manual operation SHALL be capable of consistently outperforming a Master crew.

#### Scenario: Complete an operating challenge
- **WHEN** the player succeeds at a contextual operating challenge
- **THEN** the corresponding equipment or operating event responds visibly

#### Scenario: Delegate a challenge
- **GIVEN** a qualified employee is delegated to the role responsible for an active challenge
- **WHEN** the employee responds
- **THEN** the challenge resolves according to their expertise and its outcome affects plant output

#### Scenario: Resume an interrupted challenge
- **GIVEN** a shift is saved with challenges in progress
- **WHEN** the player continues the saved game
- **THEN** the challenges, their remaining time and progress, and active effects are restored
- **AND** the shift resumes paused

#### Scenario: Compare challenge outcomes
- **WHEN** a challenge is resolved perfectly, successfully, or unsuccessfully
- **THEN** the plant temporarily gains output, continues normally, or loses output respectively
- **AND** the outcome is visible in the plant view
