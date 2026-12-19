## 1. Browser intro audio

- [x] 1.1 Show a web-only audio prompt and dismiss it on the first player interaction without consuming that interaction or changing the music preference.
- [x] 1.2 Add a regression check for the prompt and input handling.

## 2. Verification and delivery

- [x] 2.1 Export the browser game and verify title audio output after interacting, plus menu navigation and the music preference.
- [x] 2.2 Run relevant Godot checks, strict OpenSpec validation and `git diff --check`.
- [x] 2.3 Open a PR targeting development and record hosted checks.

## Verification

- Reproduced the browser autoplay restriction with an instrumented local Web export: the audio context was suspended and output was silent before interaction. After clicking the prompt, the context ran and nonzero audio samples reached the output. The prompt disappeared and the campaign menu remained usable.
- Confirmed the prompt is absent when a saved music preference is off after reload. The instrumented export and server remain outside the repository.
- All twelve Godot headless test scripts, export metadata checks, strict OpenSpec validation and `git diff --check` passed. GitHub Actions browser build and Godot tests passed on PR #14. Deployment remains pending.
