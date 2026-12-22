## ADDED Requirements

### Requirement: Live shift funds
Electricity sales SHALL increase available funds during the shift and SHALL be credited only once.

#### Scenario: Electricity is sold
- **WHEN** electricity is accepted by the grid during a shift
- **THEN** funds increase as sales accrue and settlement does not credit those sales a second time
