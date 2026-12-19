## ADDED Requirements

### Requirement: Enable the browser title soundtrack
When browser autoplay restrictions require player interaction, the opening menu SHALL explain how to enable audio without changing the saved music preference.

#### Scenario: Enable title music
- **GIVEN** music is enabled and a browser opens the game without a prior interaction
- **WHEN** the opening menu is shown
- **THEN** it offers a visible control to enable sound
- **AND** a click, tap or key press unlocks the existing title soundtrack and dismisses the prompt

#### Scenario: Respect the music preference
- **GIVEN** music is disabled in settings
- **WHEN** the player opens the menu
- **THEN** the browser audio prompt does not ask them to enable sound
- **AND** the preference remains disabled
