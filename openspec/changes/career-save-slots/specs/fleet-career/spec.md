## ADDED Requirements

### Requirement: Maintain independent manual careers
Campaign and Free Play SHALL each have ten manual career slots. Starting a new game SHALL select a slot, confirm overwriting an occupied slot, and immediately create its initial save. Manual saving SHALL be unavailable during running or paused shifts.

#### Scenario: Save at handover
- **WHEN** a player saves between shifts
- **THEN** only their current manual career slot is updated

### Requirement: Keep pooled shift-end autosaves
Each mode SHALL retain its ten most recent shift-end snapshots across all careers, including failures. Management transactions and pauses SHALL NOT add autosaves or change manual saves.

#### Scenario: Complete shifts in several careers
- **GIVEN** ten shift-end autosaves exist in one mode
- **WHEN** another shift ends in any career of that mode
- **THEN** only that mode's oldest autosave is removed

### Requirement: Select and restore a career
Continue SHALL resume the newest available checkpoint of the most recently played career. Load Game SHALL select a manual slot. Autosave History SHALL allow a player to restore a snapshot into a confirmed destination slot, preserving other careers and the historical record.

#### Scenario: Recover an overwritten career
- **GIVEN** a historical autosave belongs to a career that was replaced
- **WHEN** the player chooses a destination slot and confirms restoration
- **THEN** the historical state is restored to the selected slot without deleting its past autosaves

### Requirement: Warn before abandoning unsaved progress
The game SHALL warn before leaving an active shift or a between-shift state with unsaved changes. Between shifts it SHALL offer saving before leaving, while an active shift SHALL only allow discarding or canceling.

#### Scenario: Leave during active play
- **WHEN** the player attempts to leave during a shift
- **THEN** a warning offers discard or cancel and no mid-shift checkpoint is written
