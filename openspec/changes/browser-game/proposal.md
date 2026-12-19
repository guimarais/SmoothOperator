## Why

Players should be able to play the current Godot edition in a browser at the existing GitHub Pages address.

## What Changes

- Export the shared Godot game for the web and publish it from main through GitHub Pages.
- Keep the original HTML prototype accessible at its existing direct path.
- Document browser play and verification.

## Capabilities

### New Capabilities

- `browser-play`: Play and save the current Godot game in a browser using GitHub Pages.

### Modified Capabilities

None.

## Impact

Change ID `browser-game`, branch `feature/browser-game`, targeting `development`. Builds on the `pixel-art-career` game and `mobile-builds` CI setup. Adds a Godot Web preset and a Pages workflow; native exports remain independent.
