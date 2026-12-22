## ADDED Requirements

### Requirement: Show operating settings above full-width controls
The Operator, AuxOp and Turbineer cards SHALL show their current commanded setting as a display-only bar with its percentage immediately above equally wide minus and plus controls spanning the card. Each card SHALL show its role and mode without a secondary employee description or equipment label. On non-mobile devices, the keyboard shortcuts SHALL appear immediately left of the mode control; mobile displays SHALL omit them. The setting SHALL remain visible in Auto, while existing rules for disabling adjustments and manual takeover SHALL remain in effect.

#### Scenario: Adjust an operating setting
- **WHEN** a player adjusts an operating role using a button or keyboard shortcut
- **THEN** the bar and percentage show the new commanded setting
- **AND** the buttons remain separate from the bar

#### Scenario: Delegate an operating role
- **WHEN** an operating role is in Auto
- **THEN** its bar continues to show the current commanded setting
- **AND** manual adjustment controls remain disabled until takeover
