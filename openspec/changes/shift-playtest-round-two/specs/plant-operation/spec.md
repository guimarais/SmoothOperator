## ADDED Requirements

### Requirement: Playtest operating feedback
The operating screen SHALL show role expertise using three filled or outlined stars, staffed role portraits, Manager staff-focused status, and reactor-specific warning and danger ranges. Plant animation SHALL visibly convey steam, core glow and water returning from the turbine to the steam generator.

#### Scenario: An apprentice is assigned
- **WHEN** an apprentice is shown on a role card
- **THEN** one expertise star is filled and two are outlined

### Requirement: Autonomous corrections
Autonomous operating staff SHALL continue correcting an imperfect setting toward their operating target, with expertise affecting their response.

#### Scenario: Initial correction falls short
- **WHEN** an autonomous operating role makes an incomplete adjustment
- **THEN** it schedules another correction while its target remains active

### Requirement: Normal music rotation
Normal play SHALL rotate Coastal, Night Shift and a developed Grid Dub of comparable duration.

#### Scenario: A normal track completes
- **WHEN** a normal track finishes naturally
- **THEN** the next normal track plays in playlist order
