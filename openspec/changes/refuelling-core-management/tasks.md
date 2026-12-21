## Implementation

- [x] Record scope, frozen prototype and save migration requirements.
- [x] Implement bundle state, aging, output limits, bonus and save migration.
- [x] Implement outage economics, storage expansion, training and emergency loans.
- [x] Implement vessel inspection, swaps, installation and player feedback.
- [x] Update affected tutorial and historical checks for the new rules.
- [x] Inspect starter and large core views in the Godot desktop game.
- [x] Complete automated checks and strict OpenSpec validation.
- [ ] Human-playtest balance and touch interaction on a physical phone.
- [ ] Resolve the empty-core recovery balance: buying only one emergency bundle on credit can leave too little generation to repay the loan after one operating shift.

## Verification

- Headless Godot 4.5.1: all 16 GDScript checks passed, including core operation, outage finance, legacy save migration and existing gameplay. Export metadata, strict OpenSpec validation and `git diff --check` passed. Desktop starter and 5×5 outage screenshots were inspected; physical-device touch play remains pending.
