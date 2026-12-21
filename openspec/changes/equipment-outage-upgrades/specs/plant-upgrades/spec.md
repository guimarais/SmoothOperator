## ADDED Requirements

### Requirement: Install equipment during outages
Equipment SHALL be viewable at handover but installable only during an outage. Multiple affordable equipment installations SHALL be possible in the same outage.

#### Scenario: Install two upgrades during an outage
- **GIVEN** an outage and sufficient cash
- **WHEN** the player installs two eligible equipment upgrades
- **THEN** both are installed and each purchase is charged once

### Requirement: Progress equipment upgrades
The turbine, steam generator and switchyard SHALL have sequential +5% and +10% total upgrade levels. The second level SHALL cost three times the first. Turbine upgrades improve conversion efficiency across the operating range subject to plant limits; steam-generator and switchyard upgrades increase their respective capacity ceilings. Reactor-vessel choices and effects remain unchanged.

#### Scenario: Upgrade to the second level
- **GIVEN** the player has purchased the +5% level
- **WHEN** the player buys the second level
- **THEN** the total benefit becomes +10% and the second purchase costs three times the first
