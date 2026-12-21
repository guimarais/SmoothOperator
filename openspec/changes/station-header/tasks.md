## Tasks

- [x] Record the station-header fix and regression cases.
- [x] Move the station name to the title position and remove the planning instruction.
- [x] Verify menu visibility, planning and handover rename behavior; inspect the desktop view with normal and long station names.
- [x] Run strict OpenSpec validation and `git diff --check`.
- [x] Align the shift indicator between timer and status.
- [x] Round displayed currency consistently and retain internal precision.
- [x] Restore both role symbols on inactive cards and verify the paused view.
- [x] Re-run relevant checks, inspect the updated view and validate OpenSpec.

## Verification

- Godot 4.5.1 headless: checked the main-menu header visibility, planning state, handover rename dialog, and updated station title.
- Desktop Godot captures showed the planning view with a normal name and a 28-character name; both fit the available header space.
- Strict OpenSpec validation and `git diff --check` passed.
- The paused no-event reproduction found zero colored icon pixels before the fix and both role symbols afterward. Desktop paused and handover views were inspected, including rounding 954.81 Ƒ to 955 Ƒ.
- Godot headless checks passed for currency display and retained precision, shift planning, interactive plant controls, career saves and refuelling. Strict OpenSpec validation and `git diff --check` passed after the follow-up changes.
