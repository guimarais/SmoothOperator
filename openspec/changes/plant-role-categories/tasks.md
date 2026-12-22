## Specification milestone
- [x] Define role-category terminology and preserve the distinction between role and staff mode.
- [x] Specify three distinct minigames for each support role and the Electrician status control.
- [x] Validate the OpenSpec change and check the diff.

## Follow-up implementation
- [x] Restore the lost Electrician export-setting removal and Grid Synced button, with legacy-save coverage.
- [x] Implement missing Manager, Electrician and Maintenance minigames and reconcile existing ones with the design.
- [x] Implement and test support-role Assist, Auto, takeover, pause, persistence and accessible input for each minigame.
- [ ] Tune event scheduling, difficulty and rewards through playtesting; verify the operating view and handover.
- [x] Complete relevant Godot checks, strict validation, visual inspection and PR readiness before integration.

## Verification
- Implemented all nine support-role interactions and the Electrician status control. Balance values and human playtesting remain provisional.
- `openspec validate plant-role-categories --strict` and `git diff --check` passed.
- Godot 4.5.1: all GDScript checks passed, including support-role rewards, fault effects and retries, legacy save loading, autonomous responses, pause, persistence and one-time handover accounting.
- Inspected the operating interaction and handover at desktop size and the handover in an 800×450 simulated landscape window. Physical-device usability and balance playtesting remain pending.
- PR screenshots: [circuit routing](../../../docs/images/support-role-circuit-routing.png) and [handover review](../../../docs/images/support-role-handover-review.png).
