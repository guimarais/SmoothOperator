# Game experience milestones

Parent change: `pixel-art-career`. Planning branch: `docs/pixel-art-career-gameplay-roadmap`.

## Relationship to the existing roadmap

The user requested a main screen, visible crew position cards in the reactor graphic, different graphics for equipment variants, Campaign and Free Play, renameable stations with Coastal Station as the default, and revised gameplay mechanics.

| Milestone | Existing work it extends or reopens |
| --- | --- |
| Game entry and station identity | Extends 2.1a (campaign selection entry point) and 7.1a/b (saved careers). Separates the station identity, campaign identity and save identity before fleets are added. |
| Campaign and Free Play | Extends campaign selection and 6.3–6.5 (finite career and final contract). Adds a second game mode sharing the plant simulation. Shares the career economy and progression systems without a finale. |
| Crew position cards | Extends 2.4 (cutaway) and 5.1c (six-role autonomy). Anchors role cards in the plant view so crew assignments and control state are visible where they work. |
| Equipment variants and artwork | Extends 4.1–4.3 (equipment effects and upgrade visuals). Reopens the representation of equipment as a single baseline plus upgraded state. Multiple models will have distinct artwork and statistics. The catalog and acquisition choices remain open. |
| Gameplay redesign | Reviews 2.2–2.3a, 3.4, 5.2 and 6.1 (shift flow, controls, automation and balance). Existing shift timing, fuel cycle, wages, autonomy and campaign progression are the baseline to compare. Any replacement rules require an explicit design decision and updated requirements. |

## Implementation sequence

Each milestone will begin on a feature branch cut from development after the planning change is integrated.

| Milestone | Branch | Deliverable and completion check |
| --- | --- | --- |
| 4B.2 Main screen and modes | `feature/pixel-art-career-main-screen` | Animated main screen, isolated mode saves, Continue and New Game, settings, two initial Free Play starts and a visibly deferred third fleet start, editable station name. Verify saved progress survives mode switching and rename. |
| 4B.3 Interactive cutaway | `feature/pixel-art-career-interactive-plant` | Move all shared slider controls to compact inline controls at the corresponding equipment. Show and interact with six role cards in context. Verify manual takeover and delegated status. |
| 4B.4 Equipment catalog | `feature/pixel-art-career-equipment-models` | Three models per equipment family with distinct sprites and effects. Verify installation changes art and performance and existing upgrades migrate to equivalent models. |
| 4B.5 Operating challenges | `feature/pixel-art-career-operating-challenges` | Contextual attention indicators, timing, pattern and diagnosis prototypes, three outcomes and employee delegation. Verify each event can be completed from the plant view. |
| 4B.6 Gameplay balance | `feature/pixel-art-career-shift-balance` | Compare manual and delegated shifts, test increasing campaign difficulty and simple objectives, revise prices and pacing. Record decisions and update affected specs. |
| 5 Fleet expansion | Existing fleet milestones | Resume multi-reactor management using the validated station, equipment and role mechanics. |

## Agreed experience decisions

- Open on an animated main screen with Campaign, Free Play, Settings and Quit.
- Campaign and Free Play have separate save slots. Each mode offers Continue and New Game when a saved game exists.
- Free Play offers three starting scenarios: a small starter PWR, an established staffed station, and a small fleet. The fleet scenario depends on the fleet implementation.
- Free Play is an unlimited career with the same operating, economic, staffing and expansion systems as Campaign. It has no final contract.
- Name stations when creating or acquiring them and rename any station during handover. The default name of the first station is Coastal Station.
- Place clickable employee role cards beside their respective systems in the plant view. Expose status, personnel information and delegation.
- Replace the single upgrade state of each equipment family with a catalog of three distinct models: entry-level, efficiency-focused and capacity-focused. Models have distinct art, capacity, efficiency and cost.
- Progress from hands-on operation to supervisor and fleet manager. The initial operation loop must involve active decisions and interactions beyond moving sliders.

## Agreed gameplay constraints

- Keep the main operating screen minimalist. Equipment interactions take place directly on the plant view, with contextual feedback and compact controls. Dedicated equipment control screens are excluded.
- Introduce progressively more difficult and varied operating events as the campaign advances.
- Equipment is clickable directly in the cutaway. Contextual interactions can initiate repairs or brief operating challenges.
- Prototype three reusable interaction types: timing, visual pattern and diagnosis. Begin with one or two challenges per shift and scale their variation with campaign difficulty.
- Mini-games should affect plant outcomes and become delegable role actions.
- Each shift has one primary objective shown with a compact visual indicator.
- When events overlap, the player decides what to prioritize. Hiring employees reduces the competing demands on their attention.
- Retain three-minute active shifts. Later contracts introduce more complex events rather than longer shifts.
- Replace the shared sliders with compact direct controls beside the related equipment.
- Equipment needing attention displays a pulsing icon. Clicking the icon begins the contextual interaction.
- Challenge outcomes are Perfect (extra benefit), Successful (normal outcome) and Failed (proportional consequence or another attempt).
- Autonomous personnel handle challenges associated with their role, with performance determined by expertise.
- Skilled manual play must be capable of consistently outperforming even a fully delegated Master crew.

## Superseded prototype decisions

The approved experience design replaces the shared slider console, single-upgrade equipment representation and single-campaign entry screen. Previous completed tasks remain historical records of working prototypes. The new milestone and its acceptance checks establish the replacement behavior.

Three-minute shifts, the nominal six-shift fuel cycle, role expertise and wages, and the 45%/70%/95% autonomous delivery targets remain the current balance baseline. Change these only if playtest results warrant a documented revision. Detailed equipment statistics, mini-game timing and difficulty, event placement, starting budgets and final objectives remain tuning work.

## Playtest gates

- Compare a manual shift with contextual challenges against the existing slider-based baseline. Track decisions, repeated actions, idle time, successful completion and the player's preference.
- Test one or two challenges in an introductory shift, then overlapping events at later difficulty. Check whether each event and objective is understandable without opening a separate panel.
- Compare manual, Apprentice and Master handling of the same event. Keep the plant protections consistent and verify that skilled manual play can outperform Masters.
- Test a station with each equipment model. Verify the model trade-offs are understandable and the sprites identifiable at game scale.
- Test new and resumed Campaign and Free Play saves, rename and transfers between views. Ensure mode saves are independent.
- Record the chosen interactions and balance updates in the corresponding OpenSpec requirements.

Review the existing [design](design.md), [staffing plan](staffing-plan.md) and [gameplay research](../../../docs/research/shift-patterns.md) when running the tests.
