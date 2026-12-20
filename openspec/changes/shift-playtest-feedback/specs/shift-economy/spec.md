## ADDED Requirements

### Requirement: Purchase fresh fuel bundles
Stations SHALL accept immediate purchases up to three fresh bundles at 350 fermis between shifts or 700 during an outage. A required emergency purchase SHALL be available on credit. Refuelling SHALL consume a fresh bundle, replace an oldest installed bundle and create a spent bundle.

#### Scenario: Reload from inventory
- **GIVEN** a station has one fresh bundle and a due reload
- **WHEN** the player reloads
- **THEN** the fresh bundle is consumed, one spent bundle is created and there is no further fuel purchase charge

### Requirement: Charge spent bundle storage upkeep
Fuel consumed in operation SHALL affect endurance without a further purchase expense. Each spent bundle SHALL incur 10 fermis storage upkeep per subsequent operating shift unless reduced by infrastructure.

#### Scenario: Settle a shift after refuelling
- **GIVEN** one spent bundle is stored and no storage infrastructure is owned
- **WHEN** a shift settles
- **THEN** the statement and cash include a 10 fermi storage charge exactly once
