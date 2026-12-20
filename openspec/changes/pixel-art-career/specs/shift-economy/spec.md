## ADDED Requirements

### Requirement: Account for each shift
The game SHALL pay for accepted energy each interval, award a separate completion bonus for qualifying shifts and distinguish fresh fuel purchases from fuel endurance consumed and spent fuel storage upkeep.

#### Scenario: Pay for a reload in advance
- **WHEN** the player orders one standard replacement batch
- **THEN** cash falls by the order price and the bundle is immediately available in inventory

#### Scenario: Reconcile a profitable shift
- **GIVEN** the fuel is prepaid
- **WHEN** a shift earns revenue and consumes some of the core's cycle endurance
- **THEN** the report shows fuel consumption as a quantity and cash and shift profit are not debited again for consumed fuel

#### Scenario: Avoid duplicate payment
- **GIVEN** the shift result has been applied to the balance
- **WHEN** the player views that result again
- **THEN** neither cash nor remaining fuel changes

#### Scenario: Surplus cannot offset missed sales
- **GIVEN** two intervals each request 10 energy units at one fermi per unit
- **WHEN** the plant delivers 15 units then five units
- **THEN** sales total 15 fermis before bonuses

#### Scenario: Trip after partial delivery
- **WHEN** the plant trips after earning 60 fermis in sales
- **THEN** the player keeps 60 fermis, earns no completion bonus and retains only unconsumed fuel

### Requirement: Manage fuel cycles
The starter reactor SHALL start with three fresh batches and approximately six shifts of endurance at normal power. Actual reactor power and efficiency SHALL determine how much endurance is consumed. Fresh fuel purchases SHALL be available immediately, with a three-bundle inventory limit.

#### Scenario: Conduct a partial reload
- **GIVEN** the core is due for a reload and a fresh bundle is available in inventory
- **WHEN** the player opens a refuelling outage and installs it
- **THEN** only the oldest bundle is replaced, nominal cycle endurance is restored, one spent bundle is created and no second payment is charged

#### Scenario: Recover without fuel on site
- **GIVEN** a reload is due without an available order
- **WHEN** the operator purchases immediate emergency supply during the outage
- **THEN** the batch is available at a premium and the player can recover on credit if needed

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

### Requirement: Display fermis as currency
The game's currency SHALL be called the fermi (plural fermis), with the stylized capital F symbol Ƒ on monetary displays.

#### Scenario: Read a balance or price
- **WHEN** the player views a balance, equipment price or shift report
- **THEN** the monetary amount is displayed in fermis using Ƒ
