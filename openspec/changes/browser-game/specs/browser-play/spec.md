## ADDED Requirements

### Requirement: Play the current game in a browser
The repository SHALL provide a single-threaded web export of the shared Godot game using the existing gameplay, controls and career saves.

#### Scenario: Open the game
- **WHEN** a player opens the GitHub Pages project root in a supported browser
- **THEN** the current Godot game loads and can be operated
- **AND** the original HTML prototype remains available at `prototype.html`

#### Scenario: Resume a saved game
- **WHEN** a player saves a career and reloads in a browser with persistent storage enabled
- **THEN** the player can continue the saved career

### Requirement: Build and publish the web edition
The repository SHALL build the web edition on pull requests and publish the main branch to GitHub Pages using a GitHub Actions deployment.

#### Scenario: Check an update
- **WHEN** a pull request targets development or main
- **THEN** the web export is built without deploying or needing native signing credentials

#### Scenario: Publish the stable game
- **WHEN** main is pushed and the web build succeeds
- **THEN** the web export and original prototype are deployed to GitHub Pages
