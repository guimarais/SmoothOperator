## 1. First milestone: crew planning

- [x] 1.1 Add a pre-shift planning stage for available crew modes and preserve existing saves.
- [x] 1.2 Enforce manual takeover and prevent re-enabling Auto during a shift.
- [x] 1.3 Implement and display the Manager's planned Assist profit reward and Auto coordination.
- [x] 1.4 Verify mode locking, Manager rewards, settlement, pause and save migration; inspect the planning screen.
- [x] 1.5 Run strict OpenSpec validation and `git diff --check`; prepare a PR targeting development.

## 2. Subsequent milestones

- [x] 2.1a Redesign the operating screen and role presentation; remove employee names.
- [ ] 2.1b Replace portraits using player-provided references.
- [x] 2.2 Implement Maintenance and Electrician events, Assist difficulty adjustments, Auto retries and accessible balance controls.
- [x] 2.3 Implement reload bonuses and verify outage and next-shift accounting.
- [x] 2.4 Build Alfredo's staged tutorial and demonstrate both events.
- [x] 2.5 Add five selectable rolling autosaves per mode and migrate existing saves. See the historical [rolling-autosaves milestone](../rolling-autosaves/tasks.md), superseded by [career-save-slots](../career-save-slots/tasks.md) for ten manual slots and ten shift-end autosaves per mode.
- [ ] 2.6 Human-playtest early and later shifts, equipment, staffing and accessibility; record results and revise balance before fleet management.

## 3. Round 1 playability review

- [x] 3.1 Improve challenge visibility and audit menu/management layouts.
- [x] 3.2 Implement immediate fresh fuel purchases, inventory cap, spent storage upkeep, and migration.
- [x] 3.3 Preserve normal soundtrack progress through emergency interruptions and add skip.
- [x] 3.4 Implement eight staged Alfredo tutorial levels.
- [x] 3.5 Add plant and fleet infrastructure catalogs, purchase screens, sprites, indicators and effects.
- [x] 3.6 Verify relevant gameplay, saves and visual layouts; record human playtest gaps.
- [ ] 3.7 Plan and implement a tutorial revamp in a future change. Review the existing eight Alfredo-led lessons and current gameplay, agree on the revised learning experience and requirements, then playtest and verify the implementation.

## Verification

- Godot 4.5.1 headless: all existing GDScript checks and `tests/shift_planning.gd` passed, including Manager rewards, takeover, pause and legacy save loading. `tests/export_config.py`, strict OpenSpec validation and `git diff --check` passed.
- Initial visual inspection was blocked by display access; the subsequent GUI adjustment completed it. Round 1 integration completed in PR #17.

- GUI adjustment on the planning branch: inspected desktop captures of planning, live operation and a pump fault. Primary roles use the full central row, secondary roles appear on the right, and the station rail and compact status row are visible. Existing portraits remain placeholders pending player references.


- Round 1: all 14 Godot GDScript checks passed (including the new fuel, infrastructure and tutorial regression check); export configuration and both strict OpenSpec validations passed. Desktop captures inspected for home/mode/create/settings, planning, events, grid balance, report, personnel, equipment, both infrastructure views and lessons. Corrected the report summary collision and long infrastructure label. Native phone/tablet layout and motion sensing remain unverified; browser export built but browser runtime playtest remains pending.
- Actual desktop audio playback resumed normal track from the saved position after emergency interruption and advanced from Coastal to Night Shift on natural completion; Skip advanced to Grid Dub.
- Scripted manual coverage is about 94.89% introductory and 92.00% later; Masters delivered 83.19–85.21% under paired event schedules. Five-role baseline averages were 51.05%, 70.06%, 85.01% by expertise; with Manager, 50.70%, 70.31%, 85.28%. The Manager reliably reduces response time, but the small Apprentice delivery difference needs balancing with human feedback.
- Infrastructure bonuses and prices are provisional; fleet investments are held in the existing single-station career state until multi-station fleet management ships. New portraits await player reference pictures. Five rolling autosaves were completed by the subsequent milestone; physical-device verification remains pending.

- Station indicator adjustment: visually verified all six purchased colors in a single row inside the station card, below its name. Round 1 regression test, strict OpenSpec validation and diff check passed.

- Compact station card: removed ordinal numbering and visually verified the name and six indicators fit inside the reduced-height card. Round 1 regression and strict validation passed.

- Integration preparation: strict validation and diff check passed, with desktop screen evidence collected in [Round 1 screenshots](../../../docs/images/round-one-playtest.jpg).

- Pre-integration review: guarded stale event input, applied repair-time bonuses to ordinary pump repairs, and restored the highlighted practice-shift statement before returning to lessons. Related regression checks passed and practice results were visually inspected. Paired manual delivery remained 94.39% introductory and 91.28% later (Masters 83.10–85.85%).
