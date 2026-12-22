## ADDED Requirements

### Requirement: Place primary controls at the bottom
The operating screen SHALL place Operator, AuxOp and Turbineer controls in a wide row at the bottom of the display. The plant view SHALL be above the secondary roles and status information, which SHALL appear above the primary controls. The station rail SHALL remain accessible. Manual and delegated role controls, keyboard shortcuts, equipment hotspots, fault interactions and tutorial guidance SHALL remain functional.

#### Scenario: Operate on a landscape phone
- **WHEN** a player opens a shift on a landscape phone
- **THEN** the three primary role controls appear along the bottom within reach
- **AND** plant, secondary roles, demand, Manager and status information remain visible above them

#### Scenario: Handle an equipment event
- **WHEN** a fault or challenge occurs
- **THEN** the player can access its interaction and return to the primary controls
