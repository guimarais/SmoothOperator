## ADDED Requirements

### Requirement: Identify the current station in the operating header
The station screen SHALL show the current station name in the upper-left header and SHALL NOT display the planning instruction. The station name SHALL remain selectable for renaming at handover.

#### Scenario: Inspect a station
- **WHEN** a player enters or resumes a station
- **THEN** the header shows that station's name in the upper left without a separate planning instruction

#### Scenario: Rename at handover
- **WHEN** the player selects the station name at handover and confirms a new name
- **THEN** the upper-left header updates to the new name
