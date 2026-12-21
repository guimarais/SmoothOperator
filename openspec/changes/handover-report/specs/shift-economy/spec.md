## ADDED Requirements

### Requirement: Present shift results and current funds
The handover SHALL present a shift statement and core management in two wide panels. The statement SHALL show shift profit followed by the current funds balance, and SHALL NOT show a consumed-fuel quantity. Funds SHALL update after purchases. Fuel usage SHALL age bundles without a separate consumption charge; fresh bundle purchases and spent-fuel storage SHALL retain their existing costs.

#### Scenario: Buy a fuel bundle
- **WHEN** a player buys a bundle from the handover
- **THEN** funds shown below profit decreases by its purchase price and the shift profit remains unchanged

#### Scenario: Review an outage
- **WHEN** a player reviews an outage
- **THEN** the statement shows the outage fee, profit and current funds without overlap
