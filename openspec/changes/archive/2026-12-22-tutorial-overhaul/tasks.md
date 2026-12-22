## Implementation
- [x] Define steady-state targets and display markers with unmet-demand feedback.
- [x] Build an interactive screen tour with real controls, gating and safe training state.
- [x] Implement and update the remaining nine selectable lessons, including guided shift, startup and shutdown.
- [x] Persist lesson completion independently of careers.
- [x] Verify target calculations, tutorial interactions, accessibility and persistence.
- [x] Inspect desktop layout, run Godot checks, strict OpenSpec validation and `git diff --check`.

## Verification
- All 23 Godot GDScript checks passed under Godot 4.6.2, including tutorial, target, career and existing gameplay regressions. Targeted tutorial, target and interactive-plant checks were rerun after final calculation changes; tutorial and accessibility checks were rerun after input gating.
- Tutorial tests exercise all ten lessons, actual role and support controls, keyboard gating, persistence, the scripted events, a demand change and handover. Target tests compare predictions with the settled plant, including a grid fault and event effect.
- Inspected the screen tour, personnel, core refuelling and guided-shift views at 1280×720. The screen tour is recorded in [the screenshot](../../../../docs/images/tutorial-overhaul.png). Physical mobile touch and smaller-screen readability remain unverified.
- Strict OpenSpec validation, export configuration checks and `git diff --check` passed.
- Playtest, 2026-12-22: injected pointer events through Godot's viewport and completed all ten lessons, including the complete guided shift with all nine demand periods and both scripted events. Confirmed retry, exit, reopening and saved completion using isolated user data. The shift and transition lessons used accelerated simulation; this was not a physical touch-device test.
- Compared all nine demand periods under five equipment, crew and fault configurations (45 scenarios) against settled simulation output. Inspected the target markers at 45% and 65% demand and with a pump fault in a 1280×720 desktop window. No failures observed.
