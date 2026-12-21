## 1. Career save slots

- [x] 1.1 Implement versioned ten-slot and ten shift-end autosave storage per mode, with legacy migration.
- [x] 1.2 Implement slot selection, latest-career Continue, manual loading, recovery destination and confirmations.
- [x] 1.3 Restrict manual saves to between shifts and autosaves to shift settlement; warn before discarding.
- [x] 1.4 Verify isolation, rollover, recovery, migration, UI and exit behavior.
- [x] 1.5 Validate OpenSpec and prepare reviewed integration.


## Verification

- All 16 Godot scripts and export configuration checks passed locally. The career-slot regression exercises both per-mode limits, interleaved shift ends, failed shift autosaves, manual saves, latest-career Continue, old and overwritten career recovery, copying into an empty slot, legacy migration and duplicate result suppression, read-only re-open, and both discard and Save and leave.
- Mobile lifecycle regression verifies backgrounding pauses without writing a mid-shift checkpoint and Back prompts before discarding.
- Visually inspected the mode menu, ten-slot picker, autosave picker, restore confirmation, planning Save Game button and both exit warnings in an isolated desktop session. [Screenshots](../../../docs/images/career-save-slots.jpg).
- Web export built and ran in an isolated Chromium session; verified the active-shift before-unload event is canceled and the in-game exit warning offers no Save option. Physical mobile OS termination cannot guarantee a prompt and remains device-verification work.
- Strict OpenSpec validation and diff check passed. Pre-integration reviews addressed redundant metadata writes and legacy transaction duplicates. Hosted checks pending.
