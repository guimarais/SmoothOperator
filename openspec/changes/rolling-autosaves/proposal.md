## Why

Playtests and later fleet management need recovery from previous checkpoints. The single Campaign and Free Play autosaves currently overwrite the previous state.

## What Changes

- Retain the five newest distinct autosave snapshots independently in Campaign and Free Play.
- Continue restores the newest snapshot; a save-history screen lists selectable older snapshots.
- Preserve legacy single-snapshot files and atomically replace a mode's history only after confirmation when starting a new game.

## Impact

Parent change: `shift-playtest-feedback` task 2.5. Branch: `feature/rolling-autosaves`. Existing save locations and simulation state remain compatible.
