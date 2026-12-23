## ADDED Requirements

### Requirement: Playtest operating feedback
The operating screen SHALL show role expertise using three filled or outlined stars, staffed role portraits, Manager staff-focused status, and reactor-specific warning and danger ranges. Plant animation SHALL visibly convey steam, core glow and water returning from the turbine to the steam generator.

#### Scenario: An apprentice is assigned
- **WHEN** an apprentice is shown on a role card
- **THEN** one expertise star is filled and two are outlined

### Requirement: Autonomous corrections
Autonomous operating staff SHALL continue correcting an imperfect setting toward their operating target, with expertise affecting their response.

#### Scenario: Initial correction falls short
- **WHEN** an autonomous operating role makes an incomplete adjustment
- **THEN** it schedules another correction while its target remains active

### Requirement: Normal music rotation
Normal play SHALL rotate Coastal, Night Shift and a developed Grid Dub of comparable duration.

#### Scenario: A normal track completes
- **WHEN** a normal track finishes naturally
- **THEN** the next normal track plays in playlist order

### Requirement: Demand-driven operating variation
A normal three-minute shift SHALL present twelve 15-second demand periods and four 45-second sky phases. The visible demand curve SHALL include upcoming periods. Rod withdrawal, coolant-pump setting and turbine steam-valve opening SHALL respond to demand and to distinguishable steam and cooling conditions; actual flow SHALL be depicted and cold primary water SHALL return from the steam generator to the vessel.

#### Scenario: Changing operating conditions
- **WHEN** demand or related cooling and steam conditions change
- **THEN** the player can see the change and receive updated operating targets and autonomous staff respond to those targets

### Requirement: Manager event access
The Manager card SHALL show a Staff focused status button when no Manager interaction is pending and SHALL offer an action to open a pending crew-priority or dispatch-forecast interaction.

#### Scenario: Manager event begins
- **WHEN** a Manager interaction is active during a shift
- **THEN** the Manager card offers an action that opens that interaction

## MODIFIED Requirements

### Requirement: Display perfect operating settings
The Operator, AuxOp and Turbineer bars SHALL display a safe five-percent-step combination that delivers closest to current demand without exceeding it. Among equally delivering combinations, the game SHALL minimize fuel and coolant use, then distance from current settings. Targets SHALL reflect demand, equipment, staff assistance, active faults, steam and cooling conditions, and accumulated heat. The game SHALL provide capacity warnings without displaying a message about five-percent increments.

#### Scenario: Demand or operating conditions change
- **WHEN** demand, steam availability, cooling capacity or accumulated heat changes enough to change the safe combination
- **THEN** the markers SHALL show the updated combination

#### Scenario: Demand exceeds available capacity
- **WHEN** the plant cannot deliver the requested output because equipment capacity limits it
- **THEN** the markers SHALL show the best available safe combination and the game SHALL show a capacity warning
