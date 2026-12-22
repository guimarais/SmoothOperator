## ADDED Requirements

### Requirement: Show a day cycle during a shift
During each normal shift the plant backdrop SHALL progress through morning, afternoon, sunset and night in that order, blending between skies without changing the plant artwork. Morning SHALL show the sun on the left, afternoon SHALL have a bright sky without a visible sun, sunset SHALL retain the existing sun on the right, and night SHALL show a crescent moon and stars. The main menu SHALL retain sunset.

#### Scenario: Pause and resume a shift
- **WHEN** a shift is paused
- **THEN** the sky remains at its current point until active play resumes

#### Scenario: Restore a shift
- **WHEN** a player restores a shift with animation enabled
- **THEN** the sky corresponds to the restored active shift time

#### Scenario: Start with animation disabled
- **WHEN** a shift begins with animation disabled
- **THEN** the sky remains at morning until animation is enabled
