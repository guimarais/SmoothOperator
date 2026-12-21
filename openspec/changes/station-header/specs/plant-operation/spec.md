## ADDED Requirements

### Requirement: Identify the current station in the operating header
The station screen SHALL show the current station name in the upper-left header and SHALL NOT display the planning instruction. The station name SHALL remain selectable for renaming at handover.

#### Scenario: Inspect a station
- **WHEN** a player enters or resumes a station
- **THEN** the header shows that station's name in the upper left without a separate planning instruction

#### Scenario: Rename at handover
- **WHEN** the player selects the station name at handover and confirms a new name
- **THEN** the upper-left header updates to the new name

### Requirement: Keep operating information legible
The shift indicator SHALL appear between the timer and plant status. Currency values SHALL be displayed rounded to the nearest whole fermi without changing their underlying precision. Electrician and Maintenance cards SHALL display their role symbols when no event is active.

#### Scenario: Review an inactive role
- **WHEN** the shift is paused with no Electrician or Maintenance event active
- **THEN** both roles show their respective symbols and indicate that no event is active

#### Scenario: Display a fractional fermi
- **WHEN** the interface displays a monetary amount with a fractional part
- **THEN** it shows the nearest whole fermi while retaining the original value for calculations
