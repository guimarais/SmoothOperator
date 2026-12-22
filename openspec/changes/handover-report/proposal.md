## Why
Simplify the handover screen and remove the turbine follower feature. Parent change: `pixel-art-career`.

## What Changes
Show the shift statement and fuel management in two wider panels. Put current funds below profit, remove the consumed-fuel readout, and remove follower purchasing and operation. Keep fuel aging, bundle purchases, spent-fuel storage costs, and the equipment catalog's existing turbine efficiency model.

## Capabilities
### Modified Capabilities
- `shift-economy`: Present the shift statement and current funds.
- `plant-upgrades`: Remove the turbine follower.

## Impact
Handover and operating controls, simulation, and save fields. Players will delete affected legacy saves themselves; no save files are deleted by the game. Follow-up balancing and equipment changes are specified separately in `equipment-outage-upgrades`.
