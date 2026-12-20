## Context

The previous implementation stored five snapshots per mode in one atomically replaced file. Management transactions also wrote snapshots. The player has approved ten manual slots and ten shared shift-end autosaves independently for each mode.

## Decisions

Keep the existing per-mode paths and write a versioned atomic document containing ten slot positions, a newest-first ten-entry autosave list, a last-played slot, and a monotonic sequence. Each career has a stable identity independent of its slot, allowing recovery after a slot is repurposed. Each manual or automatic record has its own sequence and timestamp. Legacy history migrates to the first slot using its latest valid snapshot; only completed, tripped or fuel-exhausted historical states outside outages enter autosave history. Since the old format did not identify settlement writes, matching legacy result states are collapsed to their earliest retained entry. Existing mid-shift legacy progress remains recoverable.

New Game selects a slot and confirms replacement if occupied, immediately creating the initial manual save with a new career identity. Old autosaves survive slot replacement until their normal rollover. Save Game writes only the current manual slot and is disabled during running or paused shifts. Management transactions and pauses do not write checkpoints. All actual shift ends, including trips and fuel exhaustion, append one autosave. Continue identifies the most recently played career and loads its newest manual or automatic checkpoint. Load Game opens a chosen manual slot.

Autosave History is independent per mode. Restoring a historical checkpoint into its original still-matching slot requires confirmation; the player can choose an empty slot or explicitly overwrite another career instead. Copying to another slot creates a new identity and preserves the source history.

Leaving a dirty career warns before discarding progress. Between shifts the dialog offers Save and leave; active shifts offer discard or cancel and remain paused while deciding. Desktop window close follows the same rules; platform-forced termination cannot guarantee an interactive warning and never triggers mid-shift saves. Tutorial and educational sessions remain isolated.
