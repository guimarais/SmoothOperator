## ADDED Requirements

### Requirement: Provide interactive equipment events
Maintenance and Electrician events SHALL remain active until resolved. A pump fault SHALL impair cooling and a grid fault SHALL limit export. The player SHALL be able to resolve either event and eligible staff SHALL be able to assist or act autonomously.

#### Scenario: Resynchronize the grid
- **WHEN** the player holds the dial in its target range for three consecutive seconds
- **THEN** the grid fault clears and normal export is restored

### Requirement: Teach operation with Alfredo
A staged tutorial SHALL use Alfredo, a cat wearing a hardhat, to guide the player through screen components and both equipment events. Unrelated actions SHALL be blocked during each instruction, while exit and accessibility controls remain available.

#### Scenario: Learn a control
- **WHEN** Alfredo explains a control
- **THEN** the game pauses for the instruction and highlights the required action
