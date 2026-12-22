## ADDED Requirements

### Requirement: Place primary controls at the bottom
The operating screen SHALL place shorter Operator, AuxOp and Turbineer cards at the bottom, with large outlined minus and plus touch regions that remain visibly outlined when disabled. The complete station image SHALL occupy a separate area immediately above these cards. Heat and pressure, demand and output, Manager, Electrician, Maintenance and core life SHALL occupy one horizontal row above the station image. The station rail SHALL remain accessible. Manual and delegated role controls, keyboard shortcuts, equipment hotspots, fault interactions and tutorial guidance SHALL remain functional.

#### Scenario: Operate on a landscape phone
- **WHEN** a player opens a shift on a landscape phone
- **THEN** the three primary role controls appear along the bottom within reach
- **AND** the station image and touch regions do not overlap
- **AND** secondary roles and status information occupy a single row above the image

#### Scenario: Handle an equipment event
- **WHEN** a fault or challenge occurs
- **THEN** the player can access its interaction and return to the primary controls
- **AND** the normal layout returns when the interaction ends

### Requirement: Keep the full demand forecast prominent
Each shift SHALL present the whole demand profile, current position, next change, current demand and output in the secondary information row. A mini-game MAY temporarily cover the forecast while open.

#### Scenario: Review the next demand change
- **WHEN** a player looks at the demand forecast during normal operation
- **THEN** the full shift profile, current interval and next change are visible

### Requirement: Show funds and role symbols
The operating header SHALL show the player's current total funds. The compact secondary row SHALL show recognizable Manager, Electrician and Maintenance symbols alongside their role names and controls.

#### Scenario: View station funds
- **WHEN** a player views an operating shift
- **THEN** the header displays the current total funds in fermis
- **AND** the core-life and delivery card contains no monetary amount
