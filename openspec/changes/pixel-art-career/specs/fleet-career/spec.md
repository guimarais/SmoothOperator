## ADDED Requirements

### Requirement: Develop an operating team
The campaign SHALL allow the player to start by covering all plant roles personally, hire personnel, train them for roles and reactor types, and delegate those roles individually. Staff performance SHALL improve with experience. The player SHALL retain manual takeover for each role.

#### Scenario: Delegate the first reactor
- **GIVEN** a trained team is available
- **WHEN** the player assigns that team to an established reactor
- **THEN** the team performs routine operation while the player is free to operate another reactor
- **AND** the fleet overview reports that reactor’s output, financial results and events requiring attention

### Requirement: Expand and finish the campaign
The finite campaign SHALL let the player acquire additional and advanced reactors and conclude with a final contract.

#### Scenario: Complete the final contract
- **WHEN** the player satisfies the campaign finale's contractual conditions
- **THEN** the game presents the final results and marks the campaign complete

### Requirement: Fill plant roles
The campaign SHALL expose Manager, Operator, Turbineer, AuxOp, Electrician and Maintenance roles, with responsibilities, qualifications and expected performance visible to the player.

#### Scenario: Hire, qualify and assign a Turbineer
- **GIVEN** the player controls the turbine and has hired an unqualified employee
- **WHEN** the employee completes the required qualification and is assigned to turbine operation
- **THEN** the employee performs the role, the player can focus on other roles and wages are accounted for

#### Scenario: Compare experience
- **GIVEN** two employees have the same valid qualification and different experience levels
- **WHEN** each works the same simulated shift under otherwise identical conditions
- **THEN** the more experienced employee performs measurably better at their assigned role
- **AND** protective behavior remains consistent

#### Scenario: Take over a role
- **WHEN** the player takes over an assigned role
- **THEN** the player controls it immediately and the employee remains hired

### Requirement: Save and recover a campaign
The game SHALL autosave after each shift settlement and management transaction. A failed contract SHALL be recoverable without resetting campaign progress.

#### Scenario: Resume after a purchase
- **GIVEN** a player purchases training and assigns the employee to a plant
- **WHEN** the player closes and reopens the game
- **THEN** cash, training progress, assignments, plant state and campaign progress are restored without charging the purchase again

#### Scenario: Recover from a failed contract
- **WHEN** the player fails a contract and chooses to continue
- **THEN** previous earnings, staff experience and owned assets persist and the player can prepare for another attempt

### Requirement: Support multiple campaigns
The game SHALL support independently defined campaigns that reuse common plant, staff, economy and fuel systems. The first release SHALL include the first campaign, with a campaign selection entry point and independent saved campaign progress.

#### Scenario: Begin a different campaign
- **GIVEN** a player has progress saved in one campaign and another campaign is available
- **WHEN** the player starts the other campaign
- **THEN** its defined starting conditions and objectives apply, and progress in the previous campaign is preserved

#### Scenario: Complete the first campaign
- **WHEN** the first campaign ends
- **THEN** the game records its completion and returns the player to the campaign selection entry point
