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
- Inspected the screen tour, personnel, core refuelling and guided-shift views at 1280×720. The screen tour is recorded in [the screenshot](../../../docs/images/tutorial-overhaul.png). Physical mobile touch and smaller-screen readability remain unverified.
- Strict OpenSpec validation, export configuration checks and `git diff --check` passed.
