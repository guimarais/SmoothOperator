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

#### Scenario: Hire an Apprentice Turbineer
- **WHEN** the player hires a Turbineer in an empty slot
- **THEN** the employee starts as Apprentice and can assist manually or perform the qualified role autonomously

### Requirement: Progress through three expertise levels
Every role SHALL support Apprentice, Senior and Master. Promotion SHALL require experience and paid training. The starting balance uses three assigned shifts and one training shift for Senior, and six additional assigned shifts and two training shifts for Master.

#### Scenario: Complete promotion training
- **GIVEN** an Apprentice has completed three assigned shifts and the player pays for Senior training
- **WHEN** the employee completes the training shift
- **THEN** they become Senior exactly once
- **AND** they remain paid but unavailable for assistance or delegation during training

### Requirement: Manual assistance and autonomous operation
Assigned personnel SHALL offer a role-specific manual bonus of 5%, 10% or 20% according to expertise, or operate their role autonomously at corresponding proficiency. Each role SHALL support an independent mode and immediate manual takeover. Autonomous personnel SHALL resolve contextual challenges related to their roles with outcomes based on expertise.

#### Scenario: Compare employee levels
- **WHEN** Apprentices and Masters perform the same role under the same conditions
- **THEN** Masters provide stronger assistance or faster and more accurate autonomous operation
- **AND** protective behavior remains consistent

#### Scenario: Take over a role
- **WHEN** the player takes over an assigned role
- **THEN** the player controls it immediately and the employee remains hired

### Requirement: Complete plant autonomy
Each plant SHALL have one slot for each of the six roles. Full autonomy SHALL require a qualified available Manager and qualified available employees autonomously covering all other roles, an online plant, sufficient fuel for the remaining shift and no unresolved event requiring manual intervention.

#### Scenario: A role becomes unavailable
- **WHEN** the assigned AuxOp starts training
- **THEN** the plant is no longer fully autonomous and the player can cover that role manually

### Requirement: Schedule autonomous responses by expertise
Autonomous employees SHALL respond to changed operating targets, faults and challenges after randomly sampled delays of 10–15 seconds (Apprentice), 5–10 seconds (Senior), or 1–5 seconds (Master), adjusted for transfer adaptation. Command accuracy and challenge success SHALL improve with expertise. Employees SHALL respond independently to the latest target, and pending actions SHALL survive pause and reload. Manual takeover SHALL cancel pending actions immediately.

#### Scenario: Respond without a Manager
- **GIVEN** all five operating roles are delegated without a Manager
- **WHEN** grid demand changes
- **THEN** each autonomous employee adjusts independently after their expertise-based delay
- **AND** average measured delivery across comparable starter shifts is approximately 50% for Apprentices, 70% for Seniors and 85% for Masters

#### Scenario: Coordinate crew responses
- **GIVEN** an available Apprentice, Senior or Master Manager in Assist or Auto
- **WHEN** another employee schedules an autonomous response
- **THEN** their delay is reduced by 5%, 10% or 20% respectively, adjusted for Manager adaptation
- **AND** a Manager in Auto selects targets while a Manager in Assist leaves target selection to the player

#### Scenario: Insufficient fuel
- **GIVEN** the fully delegated plant lacks fuel to run the planned shift
- **WHEN** the player operates the plant under supervision
- **THEN** delegated employees continue responding and the player receives a visible warning that unattended operation is unavailable

### Requirement: Adapt personnel after transfer
Personnel SHALL retain role expertise and experience when transferred. Both assistance and autonomous proficiency SHALL be reduced by 30%, 20% and 10% during the first three assigned shifts respectively, then return to full performance.

#### Scenario: Adapt at a new plant
- **GIVEN** a Master transfers to another plant with a matching qualification
- **WHEN** four assigned shifts are worked
- **THEN** performance is 70%, 80%, 90% and 100% of their usual level respectively

### Requirement: Show employee expertise visually
Personnel portraits SHALL share the same pixel art proportions and use C0 blue for Apprentice, C1 orange for Senior and C2 green for Master. Each card SHALL display three star positions, filling earned stars and outlining unearned stars.

#### Scenario: Promote an employee
- **WHEN** an Apprentice completes Senior training
- **THEN** their shirt changes from blue to orange and the second star fills while their distinctive facial features remain unchanged

### Requirement: Account for personnel wages
Personnel SHALL be paid according to expertise, including during training, adaptation and outages. Initial wages are 20, 40 and 65 fermis per shift by expertise. Wages SHALL be shown separately in financial results and charged once for each period.

#### Scenario: Report a paid trainee
- **WHEN** an Apprentice completes a training shift
- **THEN** the paid wage is included in the shift expenses and viewing the statement again does not charge it again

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

### Requirement: Play an open-ended career
Free Play SHALL share the plant, economic, staffing and expansion systems with Campaign and allow continued operation without a final contract. Each mode SHALL maintain independent saved progress and offer New Game and Continue when applicable. Free Play SHALL offer starter PWR, established staffed station and small fleet starting scenarios, with the small fleet scenario implemented alongside fleet support.

#### Scenario: Continue in Free Play
- **WHEN** a Free Play station completes a shift
- **THEN** the player can start another shift, manage personnel, purchase equipment and expand

### Requirement: Name stations
The player SHALL choose individual station names when creating or acquiring a station and be able to rename it during handover. The default first station name SHALL be Coastal Station. Station names SHALL persist independently of campaign identity.

#### Scenario: Rename a station
- **GIVEN** a station named Coastal Station
- **WHEN** the player changes its name and reloads the save
- **THEN** the chosen name appears in the station view and fleet overview

#### Scenario: Preserve independent game modes
- **GIVEN** a player has progress saved in Campaign and Free Play
- **WHEN** they switch modes and resume either save
- **THEN** each mode restores its own station names, equipment, crew, fuel and finances
