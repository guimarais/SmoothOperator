## Tasks

- [x] Record the station-header fix and regression cases.
- [x] Move the station name to the title position and remove the planning instruction.
- [x] Verify menu visibility, planning and handover rename behavior; inspect the desktop view with normal and long station names.
- [x] Run strict OpenSpec validation and `git diff --check`.

## Verification

- Godot 4.5.1 headless: checked the main-menu header visibility, planning state, handover rename dialog, and updated station title.
- Desktop Godot captures showed the planning view with a normal name and a 28-character name; both fit the available header space.
- Strict OpenSpec validation and `git diff --check` passed.
