## ADDED Requirements

### Requirement: Account for each shift
The game SHALL pay for accepted energy each interval, award a separate completion bonus for qualifying shifts and distinguish cash paid for fuel from the expense of fuel consumed.

#### Scenario: Buy fuel
- **GIVEN** a player with 100 credits and two units in stock
- **WHEN** the player buys three units for 10 credits each
- **THEN** the balance is 70 credits and five units are available

#### Scenario: Reconcile a profitable shift
- **GIVEN** the player starts with 70 credits and five prepaid units worth 10 credits each
- **WHEN** a successful shift earns 80 credits and consumes three units with no other costs
- **THEN** the report shows 30 credits of fuel expense and 50 credits of profit
- **AND** the player has 150 credits and two units left because the fuel was already paid for

#### Scenario: Avoid duplicate payment
- **GIVEN** the shift result has been applied to the balance
- **WHEN** the player views that result again
- **THEN** neither cash nor remaining fuel changes

#### Scenario: Surplus cannot offset missed sales
- **GIVEN** two intervals each request 10 energy units at one credit per unit
- **WHEN** the plant delivers 15 units then five units
- **THEN** sales total 15 credits before bonuses

#### Scenario: Trip after partial delivery
- **WHEN** the plant trips after earning 60 credits in sales
- **THEN** the player keeps 60 credits, earns no completion bonus and retains only unconsumed fuel

### Requirement: Manage fuel between shifts
The player SHALL be able to buy batches between shifts, see estimated shifts remaining and carry unused fuel forward. Fuel consumption SHALL depend on reactor power even when sales are capped.

#### Scenario: Replenish inventory
- **GIVEN** two units remain and the forecast assumes two units per shift
- **WHEN** the operator purchases four units
- **THEN** the next shift begins with six units and the estimate rises from one to three shifts

#### Scenario: Generate excess power
- **WHEN** two otherwise identical runs meet the same demand but one maintains higher reactor power throughout
- **THEN** that run consumes more fuel without earning extra sales

### Requirement: Qualify for the completion bonus
The game SHALL award the bonus only when a normal 180-second shift completes online without a trip and total accepted energy is at least 90% of total requested energy.

#### Scenario: Meet the threshold
- **GIVEN** the shift requests 100 energy units in total
- **WHEN** the plant finishes the full shift online without a trip and delivers 90 accepted units
- **THEN** the player receives the completion bonus

#### Scenario: Miss the threshold
- **WHEN** the plant completes the same shift online with 89 accepted units
- **THEN** the player retains electricity sales and receives no completion bonus

### Requirement: Keep fuel inexpensive
Fuel expense SHALL remain a relatively small share of normal operating expenses under the baseline economic balance. Fuel procurement, staff expenses, equipment upkeep and capital purchases SHALL be reported separately.

#### Scenario: Baseline operating expenses
- **WHEN** a baseline staffed reactor completes a normal profitable shift
- **THEN** fuel expense is less than combined non-fuel operating expenses
