# Milestone 5A — Staffing and delegation

## Goal

Develop a one-person crew into a six-person operating team. Employees provide assistance during manual operation and run assigned systems when delegated. The next milestone uses this team to free the player to operate another reactor.

## Progression and costs

Every hire begins as an Apprentice in a chosen role. A plant has one slot per role. Each employee has a name, pixel art portrait, role and reactor-type qualification, experience, expertise level, wage, training progress and assignment.

| Level | Experience prerequisite | Training | Hiring or promotion cost | Wage per shift | Manual bonus |
| --- | --- | --- | ---: | ---: | ---: |
| Apprentice | Hire | — | 250 Ƒ | 20 Ƒ | 5% |
| Senior | 3 completed assigned shifts as Apprentice | 1 shift | 100 Ƒ | 40 Ƒ | 10% |
| Master | 6 additional completed assigned shifts as Senior | 2 shifts | 180 Ƒ | 65 Ƒ | 20% |

Experience accrues from completed assigned shifts in manual assistance or autonomous operation. A promotion requires its experience prerequisite and a purchased course. Training occupies the employee for its full duration and the role becomes manual or vacant. Promote once the course finishes. Pay the current-level wage through training, then the new wage from the next shift. All hired employees remain on payroll during training, transfer adaptation and outages. Display wages separately on settlement and charge each period once. Amounts and durations are initial balance settings.

Employees keep their expertise and experience when transferred to another plant. Apply a multiplier of 0.70, 0.80 and 0.90 to both manual assistance and autonomous proficiency for their first three completed assigned shifts after transfer. Restore full proficiency thereafter. A transfer to a different reactor type or role also requires the relevant qualification. The adaptation countdown advances only when the employee works an assigned shift.

## Manual and autonomous roles

The player can switch each occupied role between manual assistance and autonomous control, with immediate takeover. Vacancies and staff in training return control to the player. A crew member is paid in either mode.

| Role | Manual assistance benefit | Autonomous responsibility |
| --- | --- | --- |
| Manager | Increase earned completion bonus | Set demand targets and surface exceptions |
| Operator | Faster power response | Adjust reactor output toward the selected target |
| Turbineer | Reduce fuel consumption for the same output | Adjust turbine load toward the chosen generation setting |
| AuxOp | Improve cooling efficiency | Adjust auxiliary systems toward stable game conditions |
| Electrician | Reduce electrical losses | Handle export settings and dispatch |
| Maintenance | Shorten repair time | Handle routine minor repairs and scheduled upkeep |

Apply the 5%, 10% or 20% manual benefit to the relevant measure, multiplied by adaptation when applicable. Autonomous performance depends on expertise and adaptation. Apprentice responses take 10–15 seconds, Senior responses 5–10 seconds, and Master responses 1–5 seconds before coordination and adaptation modifiers. Each available Manager reduces other employees’ response time by 5%, 10% or 20% in both Assist and Auto. Protective trips remain consistent.

A fully autonomous plant requires an available qualified Manager and staff filling all five remaining roles in autonomous mode, an online plant, sufficient fuel for the remaining shift and no unresolved fault requiring player intervention. All expertise levels may participate.

Autonomous role commands are delayed and have expertise-dependent accuracy. A role reacts to the latest operating target when its pending timer expires. Managers in Auto track grid demand, while Managers in Assist leave target selection to the player. Without a Manager, delegated roles follow demand unless the player overrides the current target. The five-role baseline delivery averages are approximately 50%, 70% and 85% for Apprentice, Senior and Master crews. Results come from the simulation, with no sampled shift quota. Pending orders and random state are saved. Low fuel bars unattended operation, while supervised shifts can start and continue with all delegated roles active.

The purchased turbine follower and autonomous Turbineer cannot independently control turbine load at the same time. Show the active control source. A manually assisted Turbineer can improve fuel efficiency while the player uses the equipment follower.

## Interface

The Personnel screen at handover displays six role slots with distinct 17 × 16 pixel head-and-shoulders portraits, wages, experience toward promotion, training progress and transfer adaptation. Earned gold stars and outlined unearned stars indicate expertise. Shirts use Matplotlib C0 blue (#1f77b4) for Apprentice, C1 orange (#ff7f0e) for Senior and C2 green (#2ca02c) for Master. The portrait retains the employee’s face and updates shirt color and stars immediately after promotion. Controls support hiring, promotion, assignment and changing delegation. During an operating shift, show assigned personnel in the plant view, their active control source and a manual/automatic toggle per role. Training employees appear unavailable.

## Implementation order

1. Build the staff roster with one slot per role, Apprentice hiring, promotion courses, experience, payroll and the personnel screen.
2. Connect Turbineer and Operator manual bonuses and autonomous behaviors to the existing plant controls. Show portraits, active control sources and takeover.
3. Add Manager coordination and the remaining role benefits and autonomous tasks. Verify the complete crew can operate a plant while the player handles exceptions.
4. Compare manual, equipment follower and personnel control using the same demand and fault profiles. Record delivery, fuel expense, wages, manual actions and interventions.
5. Add local campaign saves for purchases, promotions, assignments, experience and shift settlement. Implement transfers and adaptation with the second reactor in milestone 5B.

## Acceptance checks

- A new hire is an Apprentice and can assist or autonomously perform their qualified role. Promotion cannot start before the experience threshold. Training temporarily disables assistance and delegation, and completion promotes exactly once.
- Under matching profiles, a Master outperforms an Apprentice in each role. A transferred Master gradually restores their original performance after three worked shifts.
- Manual assistance applies only to the assigned role, scales with expertise and adaptation, and stops when the employee enters training.
- Switching a role to manual immediately gives the player control, including when a turbine follower or Manager is present.
- A vacant or unavailable role prevents complete plant autonomy. All protective behavior is consistent across expertise and control modes.
- Payroll is charged once per operating or outage period, including for unavailable personnel, and appears in the shift statement.
- Campaign reload restores employees, assignments, money, qualifications, experience, adaptation and training progress without reapplying transactions.
