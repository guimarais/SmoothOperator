## 1. Rolling autosaves

- [x] 1.1 Preserve five distinct snapshots per mode and migrate legacy saves atomically.
- [x] 1.2 Provide Continue, save-history selection, and confirmed New Game replacement.
- [x] 1.3 Verify rollover, deduplication, mode isolation, restore, legacy migration and UI layout.
- [x] 1.4 Run relevant Godot checks, strict OpenSpec validation and diff check; prepare integration PR.

## Verification

- All 15 Godot scripts and export configuration checks passed locally. The rolling-autosave regression covers rollover, unchanged-checkpoint deduplication, older-checkpoint promotion, legacy migration, mode isolation, failed temporary writes, and New Game replacement.
- Inspected the desktop save picker and replacement confirmation with isolated test data. Selected an older snapshot without a write, confirmed New Game preserved the other mode, and canceled replacement without changing the saved history. [Screenshot](../../../docs/images/rolling-autosaves.png).
- Strict OpenSpec validation for the milestone and parent change and `git diff --check` passed. Hosted checks remain pending.

- Pre-integration review: reject malformed saved state and picker metadata, fall back to the next valid history entry, and flush buffered writes before atomic replacement. Save-dependent regression checks passed.
