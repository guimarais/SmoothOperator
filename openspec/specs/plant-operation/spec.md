# plant-operation Specification

## Purpose
Define the guided introduction to plant operation and the operating targets shown to players.
## Requirements
### Requirement: Teach the operating interface interactively
The tutorial SHALL introduce the operating screen and require players to perform each introduced interaction using the actual game interface. Read-only indicators SHALL require acknowledgement. Instructions SHALL block unrelated gameplay actions while keeping tutorial navigation and exit available. Training SHALL not affect a career.

#### Scenario: Try operating controls
- **WHEN** a player learns an operating role
- **THEN** the player SHALL increase and decrease its setting using a supported input method before continuing

### Requirement: Offer repeatable guided lessons
The tutorial SHALL provide ten independently selectable and replayable lessons covering the operating screen, reactor, coolant, turbine, equipment events, crew and planning, handover and fuel, guided shift, startup and shutdown. Completion SHALL persist between sessions. Lessons SHALL use fresh training scenarios and allow retrying failed exercises.

#### Scenario: Guided practice shift
- **WHEN** a player starts the practice shift
- **THEN** Alfredo SHALL guide a predictable online shift, demand changes, events and handover

### Requirement: Display perfect operating settings
The Operator, AuxOp and Turbineer bars SHALL display the safe steady-state combination in increments of five percent that delivers closest to current demand without exceeding it. Among equally delivering combinations, the game SHALL minimize fuel and coolant use, then distance from current settings. Targets SHALL reflect demand, equipment, staff assistance and active faults and events, and SHALL NOT move merely in response to transient plant behavior. The game SHALL indicate when demand cannot be met.

#### Scenario: Demand changes
- **WHEN** current grid demand changes
- **THEN** the markers SHALL show the combination for the new demand

#### Scenario: Demand cannot be met
- **WHEN** no safe combination can meet the current demand
- **THEN** the markers SHALL show the best available safe combination and indicate the shortfall

### Requirement: Distinct loop-ready normal-play music
Normal play SHALL offer three distinguishable instrumental tracks in the existing audio format. Coastal SHALL be a cheerful and calm city-pop composition, and Night Shift SHALL be an introspective dub-techno composition. Each new composition SHALL be 60–90 seconds and all three normal-play tracks SHALL support clean looping. Grid Dub's composition and the existing playlist behavior SHALL be preserved.

#### Scenario: Listen to the normal playlist
- **WHEN** a player listens to the three normal-play tracks
- **THEN** Coastal and Night Shift have distinct musical identities
- **AND** Grid Dub remains the existing composition

#### Scenario: Loop a track
- **WHEN** a normal-play track reaches its end and immediately restarts
- **THEN** its loop boundary SHALL be free of an audible discontinuity

#### Scenario: Return after a warning
- **WHEN** emergency music interrupts normal-play music and the warning clears
- **THEN** normal playback SHALL resume according to its existing behavior

