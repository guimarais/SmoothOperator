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

### Requirement: Organize the operating screen by role
The operating screen SHALL prioritize Operator, AuxOp and Turbineer in a wide central row, reserve a station rail on the left, and show Maintenance and Electrician on the right during planning or relevant interventions. The status row SHALL remain compact. Staff SHALL be presented by role and expertise with distinct portraits.

#### Scenario: An equipment fault occurs during operation
- **WHEN** a secondary role has an intervention requiring attention
- **THEN** its controls appear on the right while primary role controls remain available

### Requirement: Show conspicuous minigame alerts
The game SHALL display labeled challenge alerts with time remaining and distinct icons and colors. Maintenance SHALL use amber, Electrical blue and critical warnings red.

#### Scenario: Electrical event begins
- **WHEN** a grid event becomes active
- **THEN** a clearly labeled blue alert identifies the event and leads to its interaction

### Requirement: Preserve soundtrack continuity
Normal music SHALL rotate across shifts and resume after emergency music interrupts it. Settings SHALL offer a skip-track action.

#### Scenario: Recover from an emergency
- **WHEN** a warning ends
- **THEN** normal playback resumes from its interrupted position
