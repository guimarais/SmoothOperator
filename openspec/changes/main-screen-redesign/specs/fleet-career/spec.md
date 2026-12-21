## ADDED Requirements

### Requirement: Discover game modes from the main screen
The main screen SHALL present Campaign, Free Play, Tutorial and Educational mode as four equally sized, individually illustrated cards in one row, with visible titles and distinct coordinated pixel artwork. Settings and supported Quit controls SHALL be separate. Each whole card SHALL be selectable by mouse, touch and keyboard with visible focus. The plant backdrop SHALL respect the animation preference. The four choices SHALL remain visible together on landscape displays.

#### Scenario: Choose a career mode
- **WHEN** the player selects Campaign or Free Play
- **THEN** the existing mode-specific continue, new game and save options appear

#### Scenario: Select a learning mode
- **WHEN** the player selects Tutorial or Educational mode
- **THEN** the corresponding existing experience opens

#### Scenario: Use a narrow landscape screen
- **WHEN** the screen has insufficient physical width for supporting descriptions
- **THEN** all four illustrated cards and their titles remain visible without scrolling
- **AND** descriptions may be omitted
