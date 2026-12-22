## ADDED Requirements

### Requirement: Categorize plant roles
The game SHALL classify Operator, Turbineer and AuxOp as operating roles, primarily responsible for direct plant controls. The game SHALL classify Manager, Electrician and Maintenance as support roles, primarily responsible for coordination, assistance and discrete interventions. Both categories SHALL retain their existing staff modes, availability rules and manual takeover. A Manager's crew dispatch target SHALL remain a coordination control.

#### Scenario: An employee changes mode
- **WHEN** a support-role employee switches between Assist and Auto
- **THEN** the role remains a support role and the corresponding assistance or autonomous event response applies

### Requirement: Remove the Electrician export setting
The Electrician SHALL NOT have a player-adjustable or autonomous export-setting ceiling. Grid output SHALL remain subject to physical export capacity, generation, electrical losses and grid faults. Legacy saved export settings SHALL NOT restrict output. Existing electrical staff benefits, event responses and applicable outage benefits SHALL remain available.

#### Scenario: Load a legacy ceiling
- **WHEN** a saved game contains an export setting lower than available generation
- **THEN** that saved setting does not limit grid output

#### Scenario: Show grid status
- **WHEN** the grid is synchronized
- **THEN** the Electrician card displays a disabled Grid Synced button
- **WHEN** a grid fault occurs during a running shift
- **THEN** a Sync Grid button opens the grid resynchronization interaction

### Requirement: Provide three minigames per support role
The game SHALL provide at least three distinct minigames for each support role, as defined in the change design. Each SHALL have a clear trigger, player action and success and failure or expiry outcome. The player SHALL be able to handle each without an assigned employee. Eligible staff SHALL provide assistance in Assist or attempt the interaction in Auto according to expertise and adaptation, with manual takeover. Events SHALL identify their role and deadline or persistent status, support pause and save/resume, and remain accessible by mouse, keyboard and touch.

#### Scenario: Manager interactions
- **WHEN** crew-priority, dispatch-forecast or handover-review opportunities arise
- **THEN** the player can respectively order requests by urgency, select the displayed demand trend, or identify a report discrepancy
- **AND** success grants the corresponding coordination or handover reward once, while failure, expiry or skipping grants none
- **AND** handover and settlement can proceed without completing the optional review

#### Scenario: Electrical interactions
- **WHEN** the player handles grid resynchronization, electrical diagnosis or circuit routing
- **THEN** they respectively hold a dial in range for three consecutive seconds, choose the sensor check, or select a continuous route avoiding a marked fault
- **AND** successful resynchronization and routing clear their faults, while unsuccessful or expired attempts leave those faults active for retry
- **AND** an unsuccessful or expired diagnosis applies the existing temporary failed-event output penalty

#### Scenario: Maintenance interactions
- **WHEN** the player handles pump repair, a valve sequence or parts inspection
- **THEN** they respectively choose pump restoration, repeat the indicated valve sequence, or select the part matching the wear criterion
- **AND** successful repair starts the timed pump repair, and a successful valve sequence clears the valve fault
- **AND** unsuccessful or expired fault interactions remain available for retry while the fault continues to impair cooling
- **AND** successful parts inspection grants its one-time upkeep saving, while failure or expiry grants none
