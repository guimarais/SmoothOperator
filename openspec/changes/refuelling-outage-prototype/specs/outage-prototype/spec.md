## ADDED Requirements

### Requirement: Explore refuelling and core inspection
The throwaway prototype SHALL present 3×3, 4×4 and 5×5 vessel grids with three fuel-usage categories, an accessible drag or selection interface, and projected output, usage, fuel life and arrangement bonus.

#### Scenario: Calculate the arrangement bonus
- **WHEN** the prototype evaluates any core arrangement
- **THEN** Burnup Bonus SHALL be between zero and 5%, including the penalty for empty positions

#### Scenario: Rearrange or refill a position
- **WHEN** a player moves an installed bundle to another position or installs fresh fuel during an outage
- **THEN** the prototype updates the core and its projected values

#### Scenario: Bundle reaches its usage limit
- **WHEN** a bundle is exhausted during operation
- **THEN** the prototype removes it, reduces the output cap in proportion to occupied positions and increases remaining bundle usage by the inverse proportion

### Requirement: Explore outage costs and credit
The prototype SHALL model fresh fuel storage, outage costs, eligible staff discounts, fuel purchases and interest-free emergency credit.

#### Scenario: Emergency loan repayment
- **WHEN** an operating shift ends with emergency loans due
- **THEN** the prototype repays them after settlement if funds suffice and otherwise ends the career

#### Scenario: Employee in training
- **WHEN** an assigned employee is training during an outage
- **THEN** they do not discount the outage fee and their training advances
