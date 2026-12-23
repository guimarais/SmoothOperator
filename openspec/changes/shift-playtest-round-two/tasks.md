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

## Follow-up playtest
- [x] Add 12 demand periods, distinct visible operating conditions and demand-following pay; preserve saved shifts.
- [x] Correct primary flow, show actual flow and make Manager events accessible from its status button.
- [x] Add and verify a root Linux build-and-launch script.
- [x] Specify the dedicated minigame tutorial without implementing it.
- [x] Run regression, visual, build and OpenSpec checks; record balance and limitations.

- Follow-up: The new `play.sh` imported, exported and launched a Linux build with a desktop window; a failed build was also verified to stop before launch. The 1280×720 operating screen was inspected in `docs/images/shift-playtest-round-three.png`. The normal sky remains four 45-second phases with existing five-second transitions. ShellCheck was unavailable; `bash -n` passed.
- Follow-up regression: zero-demand full payment, over-delivery penalty, legacy and current save migration, Manager event access, 12 periods and all three target ranges passed. Gameplay, equipment, economy, personnel, challenges, tutorials, saves, sky and audio checks passed. In six paired event scenarios, reactive manual target-following scored 81.8–87.7% and Master Auto 75.0–82.7%; the 90% bonus and new pacing need human playtesting. Across 20 seeds, unguided Apprentice, Senior and Master crews averaged 71.26%, 74.03% and 80.62% tracking; Manager coordination improved those averages.

## Stable targets and warning music
- [x] Align normal conditions and recommended settings with 15-second demand periods; persist the current target across saves.
- [ ] Add the distinct warning music.
- [x] Add prioritized red/orange station-card alerts with reduced-motion support.
- [ ] Verify timing, save/resume, alert transitions, playback and visual behavior; record checks and listening limitations.

- Stable targets: Godot regression checks covered fixed targets through heat and faults, boundary refresh, in-progress save restore, legacy saves and delayed Auto corrections. Reduced-motion desktop captures were inspected for orange and red alert priority. The Sound-generated warning track could not be saved because its local downloader timed out; until it is available, heat or pressure warnings retain normal music. Urgent faults continue to use the existing urgent track.
