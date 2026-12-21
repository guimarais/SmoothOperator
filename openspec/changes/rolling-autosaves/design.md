## Context

The existing checkpoint writer serializes the whole plant and crew into a dictionary and atomically renames a temporary file. The menu exposes one Continue action per mode.

## Decisions

Keep the existing per-mode file paths and atomically serialize a wrapper containing an array of at most five complete snapshots, newest first. Each snapshot records its local save time for the picker. A legacy dictionary is read as a one-entry history; the next write upgrades the format. An unchanged latest checkpoint is skipped. Saving a state that exactly matches an older checkpoint moves it to the front without consuming another history slot. A failed write must retain the previous file.

Continue defaults to the most recent valid snapshot. Show a separate Save history action with station name, shift, phase, cash and save date for each available entry. Restoring an older snapshot preserves the existing history; subsequent distinct saves roll forward normally. Loading alone does not write a new checkpoint. The other mode's history is independent.

Starting New Game after confirmation writes a fresh one-entry history atomically. Cancellation leaves it intact. Tutorial and educational sessions remain separate.

The later [career-save-slots decision](../career-save-slots/design.md) supersedes this historical five-checkpoint design.
