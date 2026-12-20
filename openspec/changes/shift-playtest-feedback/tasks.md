## 1. First milestone: crew planning

- [x] 1.1 Add a pre-shift planning stage for available crew modes and preserve existing saves.
- [x] 1.2 Enforce manual takeover and prevent re-enabling Auto during a shift.
- [x] 1.3 Implement and display the Manager's planned Assist profit reward and Auto coordination.
- [x] 1.4 Verify mode locking, Manager rewards, settlement, pause and save migration; inspect the planning screen.
- [ ] 1.5 Run strict OpenSpec validation and `git diff --check`; prepare a PR targeting development.

## 2. Subsequent milestones

- [x] 2.1a Redesign the operating screen and role presentation; remove employee names.
- [ ] 2.1b Replace portraits using player-provided references.
- [ ] 2.2 Implement Maintenance and Electrician events, Assist difficulty adjustments, Auto retries and accessible balance controls.
- [ ] 2.3 Implement reload bonuses and verify outage and next-shift accounting.
- [ ] 2.4 Build Alfredo's staged tutorial and demonstrate both events.
- [ ] 2.5 Add five selectable rolling autosaves per mode and migrate existing saves.
- [ ] 2.6 Human-playtest early and later shifts, equipment, staffing and accessibility; record results and revise balance before fleet management.

## Verification

- Godot 4.5.1 headless: all existing GDScript checks and `tests/shift_planning.gd` passed, including Manager rewards, takeover, pause and legacy save loading. `tests/export_config.py`, strict OpenSpec validation and `git diff --check` passed.
- Initial visual inspection was blocked by display access; the subsequent GUI adjustment completed it. PR preparation and hosted verification remain pending.

- GUI adjustment on the planning branch: inspected desktop captures of planning, live operation and a pump fault. Primary roles use the full central row, secondary roles appear on the right, and the station rail and compact status row are visible. Existing portraits remain placeholders pending player references.
