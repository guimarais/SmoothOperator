## ADDED Requirements

### Requirement: Plan crew modes before a shift
The game SHALL let the player set available crew roles to Assist or Auto before a shift. During an active shift the player SHALL be able to take over an Auto role immediately, but SHALL NOT enable Auto until the next planning stage.

#### Scenario: Take over during a shift
- **GIVEN** a role was planned in Auto
- **WHEN** the player takes it over during the shift
- **THEN** its autonomous actions stop immediately and cannot be re-enabled until planning

### Requirement: Reward the planned Manager mode
A Manager planned in Assist SHALL add 1%, 2% or 5% of positive shift profit after normal expenses by expertise. A Manager planned in Auto SHALL select targets and speed autonomous staff responses. An Auto Manager taken over during a shift SHALL NOT receive the Assist reward for that shift.

#### Scenario: Prevent a mode-switch reward
- **GIVEN** a Manager was planned in Auto
- **WHEN** the player takes over during the shift
- **THEN** the Manager stops coordinating autonomous staff and no Assist profit reward is paid

### Requirement: Keep rolling mode-specific saves
Campaign and Free Play SHALL independently retain ten manual career slots and the ten most recent shift-end autosaves across careers, and allow the player to select an older snapshot. Starting a new game SHALL warn before replacing an occupied manual slot; other autosaves remain until rollover.

#### Scenario: Resume an older save
- **WHEN** the player selects an older Campaign snapshot
- **THEN** that snapshot is restored without modifying the Free Play history

### Requirement: Acquire ancillary infrastructure
The game SHALL provide separate station and fleet infrastructure screens with six optional structures each, available between shifts. Unowned sprites SHALL be grey and owned sprites colored. Each station SHALL show six fixed ownership indicators matching the station structure colors in one horizontal row inside the station card directly below its name. Station cards SHALL omit ordinal numbers. The fleet structures SHALL cost substantially more than station structures and apply their benefits automatically.

#### Scenario: Purchase a station structure
- **WHEN** the player buys a station infrastructure improvement
- **THEN** its sprite and station indicator become colored, its benefit applies and the purchase persists
