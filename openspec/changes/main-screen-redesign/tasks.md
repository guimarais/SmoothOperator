## Implementation

- [x] Record the agreed main-screen scope and preserve existing mode and save behavior.
- [x] Create four coordinated illustrated cards and separate settings and quit controls.
- [x] Verify card focusability, routing and existing motion preference behavior.
- [x] Inspect desktop and simulated 800×450 landscape-phone layouts.
- [x] Run relevant Godot checks, strict OpenSpec validation and `git diff --check`.
- [ ] Playtest touch interaction and readability on a physical phone.
- [x] Implement and inspect the four shift sky variants and transitions.
- [x] Verify pause, restore, reset, menu sunset and disabled-animation behavior.

## Verification

- Godot 4.5.1 headless: main-screen routing and geometry, browser audio, game modes, career save slots, and accessibility/atmosphere checks passed. Desktop and an 800×450 window were rendered and inspected; compact layout hides descriptions. Existing animation preference controls the plant backdrop. Physical-phone testing remains pending.
- After adding detail to all four illustrations, inspected the desktop screen again and reran the main-screen routing check, strict validation and `git diff --check`.
- Shift sky: inspected all four desktop renders; `tests/shift_sky.gd`, main-screen, accessibility, career saves and shift-planning checks passed. Strict OpenSpec validation and `git diff --check` passed.
- Crescent moon: inspected the night render and reran `tests/shift_sky.gd`, strict OpenSpec validation and `git diff --check`.
