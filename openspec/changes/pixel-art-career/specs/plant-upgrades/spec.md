## ADDED Requirements

### Requirement: Reinvest earnings in equipment
The player SHALL be able to purchase improvements to steam generators, reactor pressure vessels, turbines and switchyards and see their effects in later shifts.

#### Scenario: Buy an improvement
- **GIVEN** a player has 150 credits and selects an available upgrade priced at 100 credits
- **WHEN** the player confirms the purchase
- **THEN** the balance becomes 50 credits and the upgraded component is in service during the next shift

#### Scenario: Verify the benefit
- **GIVEN** the player has recorded performance under conditions where the selected component limits the plant
- **WHEN** the player repeats those conditions after upgrading that component
- **THEN** the performance measure advertised for that upgrade improves

### Requirement: Choose early automation or efficiency
After the first profitable shift the player SHALL be able to afford either a switchable turbine follower or a fuel efficiency upgrade.

#### Scenario: Delegate repeated inputs
- **GIVEN** the purchased follower is active
- **WHEN** the operator selects 60% power and grid demand changes to 75%
- **THEN** turbine load follows the operator’s 60% setting until the player changes it or takes manual control

#### Scenario: Override automation
- **WHEN** the operator switches the follower off and sets turbine load manually
- **THEN** subsequent power commands leave the manual turbine setting unchanged

#### Scenario: Choose efficiency
- **WHEN** the operator buys efficiency instead and repeats the same delivery profile
- **THEN** the plant uses less fuel and the player still controls the turbine manually

### Requirement: Distinct equipment benefits
Upgrades SHALL provide equipment-specific improvements: steam generator heat transfer, RPV thermal capacity, turbine fuel economy and switchyard export capacity. Auxiliary pumps SHALL reduce net electrical output in proportion to their operation.

#### Scenario: Compare the equipment benefits
- **WHEN** a single component is upgraded in an otherwise identical plant
- **THEN** its associated performance measure improves when that component is limiting

#### Scenario: Pumping consumes electricity
- **WHEN** two otherwise equal steady operating conditions differ only in pump operation
- **THEN** the higher pumping demand reduces net electricity available to sell

### Requirement: Choose equipment models
Each equipment family SHALL offer three initial purchasable models (entry-level, efficiency-focused and capacity-focused) with distinct prices, effects and recognizable pixel art. Installed models SHALL determine plant performance and visual appearance.

#### Scenario: Compare two turbine models
- **WHEN** the player compares available turbine models
- **THEN** their graphics, cost and performance characteristics are visible
- **AND** after installation the plant view and simulation reflect the selected model

#### Scenario: Replace an installed model
- **GIVEN** a player is at an eligible handover or outage with enough credits
- **WHEN** the player selects another model in the same family
- **THEN** the full listed price is charged and the chosen model replaces the installed model
- **AND** selecting the installed model does not charge the player

#### Scenario: Continue an existing career
- **GIVEN** a save created before the equipment catalog
- **WHEN** the player resumes it
- **THEN** existing upgraded vessels, steam generators and switchyards become capacity models
- **AND** an efficient turbine becomes the efficiency model and other equipment becomes entry models
- **AND** migration preserves the existing equipment benefits without a charge
