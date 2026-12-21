> Historical milestone. Superseded by the career-save-slots requirements.

## ADDED Requirements

### Requirement: Retain and restore recent autosaves
Campaign and Free Play SHALL independently retain up to five complete recent autosave snapshots, newest first. Continue SHALL restore the most recent snapshot and a save-history picker SHALL allow selecting any retained snapshot. Loading alone SHALL NOT create another autosave.

#### Scenario: Roll a full history
- **GIVEN** five snapshots exist in one mode
- **WHEN** another distinct checkpoint is saved
- **THEN** the newest checkpoint is retained and the oldest is removed

#### Scenario: Restore an earlier checkpoint
- **WHEN** a player selects an older snapshot
- **THEN** its full career state is restored, the other mode is unchanged, and the next distinct checkpoint is appended to the existing history

#### Scenario: Migrate a legacy save
- **GIVEN** a mode has a valid legacy single-snapshot file
- **WHEN** the player continues and then saves a distinct checkpoint
- **THEN** both the old and new snapshots are available

#### Scenario: Replace one mode's history
- **WHEN** the player confirms starting a new game in a mode
- **THEN** only that mode's history is replaced by the new initial checkpoint
