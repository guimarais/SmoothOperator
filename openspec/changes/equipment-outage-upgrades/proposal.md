## Why
Plan more coherent equipment upgrades and a more valuable maintenance workshop. This is future work after `handover-report`; no behavior changes are implemented by this proposal.

## What Changes
Increase the workshop's routine-upkeep discount from 10% to 20%. Require equipment installation during outages, allowing multiple installations. Replace turbine, steam generator and switchyard choices with sequential +5% and +10% total upgrade levels. Leave reactor-vessel upgrade options and behavior unchanged except for the common outage installation rule.

## Capabilities
### Modified Capabilities
- `plant-upgrades`: Sequential component upgrades and outage installation.
- `shift-economy`: Maintenance workshop upkeep reduction.

## Impact
Future economy, equipment catalog, simulation and balancing. See `docs/research/pwr-equipment-upgrades.md` for real-world context; game percentages are fictional balancing choices.
