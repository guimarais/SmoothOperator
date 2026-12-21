## ADDED Requirements

### Requirement: Inspect and arrange the reactor core
The player SHALL inspect individual fuel positions between shifts and during an outage. The starter core SHALL have nine positions, and Free Play SHALL offer medium and large cores with sixteen and twenty-five positions. During an outage the player SHALL be able to swap positions and install fresh bundles into selected positions.

#### Scenario: Rearrange fuel
- **WHEN** the player selects two positions during an outage
- **THEN** their contents are swapped and the projected Burnup Bonus updates

### Requirement: Age and retire individual bundles
Each bundle SHALL gain usage based on operation and retire automatically at its limit. Missing bundles SHALL reduce maximum output in proportion to the filled fraction and multiply remaining bundle usage by the inverse fraction. An empty core SHALL require refuelling.

#### Scenario: Two empty starter positions
- **GIVEN** seven of nine positions are filled
- **THEN** maximum output is seven ninths and remaining fuel usage is multiplied by nine sevenths

### Requirement: Limit Burnup Bonus
The core arrangement SHALL give a fuel endurance bonus between zero and five percent, reduced in proportion to the fraction of empty positions.

#### Scenario: Empty core
- **WHEN** no fuel positions are filled
- **THEN** Burnup Bonus is zero

### Requirement: Pay for outages and fuel
A refuelling outage SHALL take one shift and charge payroll plus an outage fee. Available Manager, Electrician and Maintenance staff SHALL each reduce the fee by 1, 2 or 5 percentage points by expertise, adjusted for adaptation. Fresh storage SHALL start at five and be expandable to ten.

#### Scenario: Staff training
- **WHEN** an outage takes place
- **THEN** staff training advances and unavailable staff do not discount the outage fee

### Requirement: Emergency loan repayment
A player SHALL be able to finance required recovery using up to three interest-free loans, due after the next operating-shift settlement. Insufficient repayment funds SHALL end the career. Optional purchases SHALL require sufficient cash.

#### Scenario: Repay after settlement
- **WHEN** a shift ends with emergency loans due
- **THEN** the game first settles operating revenue and expenses, then repays the loans or ends the career if funds are insufficient

### Requirement: Migrate existing careers
Existing saved careers SHALL load into the individual-bundle model without a free fuel purchase or loss of remaining fuel endurance.

#### Scenario: Resume a legacy career
- **WHEN** a save with three fuel cohorts is loaded
- **THEN** the saved inventory and remaining fuel are preserved and the core is converted to nine positions
