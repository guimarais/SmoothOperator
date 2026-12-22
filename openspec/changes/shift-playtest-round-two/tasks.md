## Implementation
- [x] Prototype operating visual treatments, obtain player review, and capture the prototype on a throwaway branch.
- [x] Correct autonomous operating behavior and verify role response.
- [x] Update Manager, expertise, portraits, funds and safety zones.
- [x] Improve plant steam, glow and return-flow presentation.
- [x] Extend Grid Dub and verify natural playlist rotation.
- [ ] Obtain player listening feedback on Grid Dub and complete review and integration.

## Verification
- Godot 4.5.1: existing gameplay, economy, staff, tutorial, saves, mobile lifecycle, music and other checks passed, with updated regression checks for live funds, old in-progress saves and repeated autonomous corrections. The operating tour was updated for the removed Manager controls.
- Twenty-seed autonomous averages without a Manager were 83.37%, 89.08% and 92.02% for the three expertise levels; paired six-shift checks kept manual delivery ahead of Master automation. Balance remains subject to human playtesting.
- Desktop capture inspected at 1280×720: `docs/images/shift-playtest-round-two.png`. Reduced motion remains tied to the existing animation clock. Physical-device inspection remains pending.
- Desktop playback with a dummy audio device, seeking near each ending, naturally advanced Coastal → Night Shift → Grid Dub → Coastal. This verifies playback transitions, not audible quality. PCM checks passed: 73.85, 85.71 and 87.27 seconds; listening feedback on the new composition remains pending.
- Export configuration, strict OpenSpec validation and `git diff --check` passed. The player chose Plant centre (variant A); the prototype is captured on `prototype/shift-playtest-round-two` (`56d10e1`).
