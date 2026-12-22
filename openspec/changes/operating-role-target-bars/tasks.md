## Implementation
- [x] Refine all three operating-role cards while preserving controls and modes.
- [x] Verify settings, interaction, Auto and mobile behavior with relevant Godot checks.
- [x] Inspect desktop and simulated phone layouts and record verification.
- [x] Run strict OpenSpec validation and `git diff --check`; assess PR readiness.

## Verification
- Godot 4.5.1: interactive plant, accessibility/atmosphere, support roles and mobile lifecycle tests passed. Checked full-width button geometry and existing Auto/manual takeover behavior.
- Inspected the operating screen at 1280×720 and in an 800×450 desktop window. The smaller window does not emulate Godot's mobile feature flag; physical-phone readability and touch testing remain pending.
- Strict OpenSpec validation and `git diff --check` passed. The desktop screenshot is in `docs/images/operating-role-target-bars.png`.
