## Why
The six plant roles need a shared vocabulary that distinguishes continuous control of plant equipment from coordination and event-based support. Each support role also needs enough varied interactions to sustain play.

## What Changes
- Define Operator, Turbineer and AuxOp as operating roles, and Manager, Electrician and Maintenance as support roles.
- Specify three distinct minigames per support role, including their triggers, player actions and outcomes.
- Specify the removal of the Electrician's export-setting control and a grid synchronization status action, preserving existing support and event behavior.

## Capabilities
### Modified Capabilities
- `plant-operation`: Role categories, support-role interactions and electrical status.

## Impact
This is an implementation change on `feature/plant-role-categories`, extending `pixel-art-career` and `shift-playtest-feedback`. Gameplay implementation is included; tuning and human playtesting remain follow-up work.
