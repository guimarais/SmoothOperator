## ADDED Requirements

### Requirement: Distinguishable normal-play music
Normal play SHALL offer three audibly distinct relaxed tracks. The existing Grid Dub track SHALL be retained; Coastal and Night Shift SHALL be replaced with distinct compositions. Existing playlist rotation, interruption recovery, skip and music preference SHALL continue to work.

#### Scenario: Listen to the normal playlist
- **WHEN** a player listens to all three normal-play tracks
- **THEN** Coastal, Night Shift and Grid Dub have distinguishable melodies and arrangements
- **AND** Grid Dub remains unchanged

#### Scenario: Return after a warning
- **WHEN** emergency music interrupts a normal-play track and the warning clears
- **THEN** the normal playlist resumes according to its existing behavior
