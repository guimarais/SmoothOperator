## 1. Browser game

- [x] 1.1 Add a single-threaded Godot Web export preset and reuse the pinned export template setup.
- [x] 1.2 Build the web game on PRs and deploy main to GitHub Pages, retaining the prototype.
- [x] 1.3 Document local export, deployment setup and browser save limitations.

## 2. Verification and delivery

- [x] 2.1 Export the game and test startup, controls and save/reload in a browser at a project subpath.
- [x] 2.2 Run relevant Godot checks, `git diff --check` and strict OpenSpec validation.
- [ ] 2.3 Prepare a PR targeting development with verification; verify hosted Pages after release.

## Verification

- Godot 4.5.1 single-threaded Web release export succeeded. In a local browser at `/SmoothOperator/`, started a campaign and shift, changed control rods, reloaded and resumed the saved campaign paused with the setting preserved.
- All eleven Godot headless test scripts and the export metadata check passed. `openspec validate browser-game --strict`, `git diff --check` and shell syntax validation passed.
- Hosted GitHub Actions/Pages deployment, audio playback and mobile browser testing remain pending. Pages must use GitHub Actions as its source.
