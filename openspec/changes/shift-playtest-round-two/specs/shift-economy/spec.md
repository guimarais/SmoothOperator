## ADDED Requirements

### Requirement: Live shift funds
Electricity sales SHALL increase available funds during the shift and SHALL be credited only once.

#### Scenario: Electricity is sold
- **WHEN** electricity is accepted by the grid during a shift
- **THEN** funds increase as sales accrue and settlement does not credit those sales a second time

### Requirement: Pay for demand following
The game SHALL pay a fixed maximum rate scaled by tracking accuracy, penalizing both over-delivery and under-delivery, including when demand is zero.

#### Scenario: Zero demand
- **WHEN** demand and output are both zero
- **THEN** the player earns the full demand-following payment for that interval
