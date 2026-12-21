## Implementation
- [x] Record handover scope and the separate future equipment work.
- [x] Replace the handover cards, move funds below profit, and preserve fuel operations.
- [x] Remove follower purchase, controls, simulation and save fields.
- [x] Update affected tests and verify normal and outage handovers visually.
- [x] Run relevant Godot checks, strict OpenSpec validation and `git diff --check`.

## Verification
- All 18 Godot checks and export metadata checks passed with Godot 4.5.1. Both OpenSpec changes validated strictly and `git diff --check` passed. Inspected normal and outage handovers and checked that a fuel purchase updates funds without altering shift profit. The tutorial's fuel action positions were updated. Physical-device touch testing remains pending.
- Updated player-facing balance labels to Funds, inspected the handover and reran the handover check and strict validation.
