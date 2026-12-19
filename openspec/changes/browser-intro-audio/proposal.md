## Why

Browsers suspend audio until the player interacts with the page, so the title theme is silent when the browser game first opens.

## What Changes

- Make the first interaction needed for browser audio clear on the main menu.
- Preserve the existing soundtrack and music preference.

## Capabilities

### Modified Capabilities

- `browser-play`: Explain the interaction needed to enable title music in browsers.

## Impact

Change ID `browser-intro-audio`, branch `fix/browser-intro-audio`, targeting `development`. Builds on `browser-game` and the `pixel-art-career` soundtrack requirements. Native play and the music setting are unchanged.
