## ADDED Requirements

### Requirement: Distinct loop-ready normal-play music
Normal play SHALL offer three distinguishable instrumental tracks in the existing audio format. Coastal SHALL be a cheerful and calm city-pop composition, and Night Shift SHALL be an introspective dub-techno composition. Each new composition SHALL be 60–90 seconds and all three normal-play tracks SHALL support clean looping. Grid Dub's composition and the existing playlist behavior SHALL be preserved.

#### Scenario: Listen to the normal playlist
- **WHEN** a player listens to the three normal-play tracks
- **THEN** Coastal and Night Shift have distinct musical identities
- **AND** Grid Dub remains the existing composition

#### Scenario: Loop a track
- **WHEN** a normal-play track reaches its end and immediately restarts
- **THEN** its loop boundary SHALL be free of an audible discontinuity

#### Scenario: Return after a warning
- **WHEN** emergency music interrupts normal-play music and the warning clears
- **THEN** normal playback SHALL resume according to its existing behavior
