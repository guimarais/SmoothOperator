## Implementation
- [x] Record the operating-screen scope and relevant parent requirements.
- [x] Consolidate secondary roles and status into one row, with a prominent full-shift demand forecast.
- [x] Maximize the station image and shorten the primary cards with large outlined touch regions.
- [x] Align equipment hotspots, tutorial guidance and existing checks.
- [x] Inspect desktop and simulated landscape-phone layouts and event interactions.
- [x] Run relevant Godot checks, strict OpenSpec validation and `git diff --check`.
- [x] Compact the header and secondary row, show Funds in the header, and restore secondary role symbols.
- [x] Verify the updated header, role actions, forecast and layout at desktop and simulated phone sizes.

## Verification
- Physical-phone usability testing remains pending.
- Single-row revision: Godot 4.5.1 interactive plant, operating challenges, accessibility, playtest, shift planning, mobile lifecycle and handover checks passed. Inspected desktop and an 800×450 simulated landscape window and exercised a pump-repair mini-game. Actual pointer clicks adjusted all three primary controls and selected a scaled plant hotspot. Strict OpenSpec validation and `git diff --check` passed.
- Compact header revision: inspected the operating screen at desktop and simulated phone sizes, plus the handover with a long station name and large funds balance. Pointer input and the interactive plant, challenge, accessibility, shift planning, mobile lifecycle, handover and game-mode checks passed; strict validation and `git diff --check` passed.
- Removed the monetary amount from the core-life card and visually inspected the operating screen; strict validation and `git diff --check` passed.

- Integration with main-screen redesign and support-role interactions: all Godot tests, export configuration, strict validation and `git diff --check` passed. Inspected the integrated desktop operating screen; physical-phone testing remains pending.
