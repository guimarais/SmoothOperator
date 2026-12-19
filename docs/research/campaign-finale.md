# A finite campaign and its final contract

## What the games demonstrate

| Game | Documented system | Implication for Smooth Operator |
| --- | --- | --- |
| Factorio | Wube built an end-to-end playable expansion early. Its first complete playthrough took 370 hours. The team reported repetition and grind, then reduced costs and steps, improved controls and made planets more distinct. [Development retrospective](https://www.factorio.com/blog/post/fff-417) | Test the entire reactor career with provisional assets and prices. Each advanced reactor needs its own management challenge, and delegation should reduce repetition as the fleet grows. |
| shapez 2 | Players deliver increasingly complex products to unlock new mechanisms and expand into larger interconnected production systems. [Developer site](https://shapez2.com/) | Make contracts progressively require new abilities. Let the player choose how to satisfy the requirement with available equipment and teams. |
| Two Point Hospital | Completing Star objectives rewards players with facility upgrades and new hospitals. The interface displays progress toward the objectives. [SEGA game page](https://asia.sega.com/two-point-hospital-fullhealthcollection/en/) · [Official getting-started guide](https://support.sega.com/hc/en-us/articles/360000328457-Getting-Started) | Give each career chapter a clear completion requirement, with optional excellence targets that reward mastery without blocking the next chapter. |
| Against the Storm | Over a cycle, players accumulate rewards from intermediate settlements and pursue a special final settlement with a distinct objective. The cycle closes with successful completion of that objective. [Developer's Cycles Reforged update](https://eremitegames.com/cycles-reforged-update/) | Make the final contract a visible destination from the beginning. Earlier investments prepare the player for a demanding concluding scenario that combines the systems they learned. |

These sources explain the games' design decisions. Their lessons suggest hypotheses for Smooth Operator, and actual enjoyment must be measured in playtests.

## Recommended campaign

Start with six chapters. Use the existing three-minute shift format, with two to four shifts per chapter as an initial balance target. Unlock the next chapter through a concrete accomplishment. Players can earn additional revenue with another available contract when needed.

| Chapter | Required accomplishment | Main decisions |
| --- | --- | --- |
| 1. First shift | Deliver the contracted energy with the starter PWR. | Learn output control and manage the first shift budget. |
| 2. Improve the plant | Earn and install one meaningful improvement, then meet a more variable demand profile. | Compare automation, capacity and efficiency purchases. |
| 3. Hand over | Qualify staff and complete a shift with at least one role delegated. | Hire, train, assign and evaluate the team. |
| 4. Expand the fleet | Meet a shared contract using two reactors. | Allocate demand and attention, cover staff roles and handle competing interruptions. |
| 5. Modernize | Bring an advanced reactor into operation and establish fuel supply for the fleet. | Learn the advanced design, develop appropriate personnel and decide between purchasing fuel services and ownership. |
| 6. Grid reliability contract | Supply the regional grid over three linked shifts, including one forecast demand increase and a simulated equipment interruption. | Coordinate fleet dispatch, staffing and inventory while operating within the game's limits. |

The final contract should require a fleet because that is the payoff for training and expansion. It should include a visible cumulative accepted-energy target of at least 90%, a fuel adequacy requirement and a nonnegative closing cash balance after operating expenses. Allow alternative equipment and staffing choices within those constraints. Owning the enrichment plant can be worthwhile but should be optional if a reliable external procurement contract meets the same goal. Do not require the player to deliberately produce surplus energy. Use existing fictional operating limits and protective behavior; deliberate safe shutdown remains available.

Show a chapter map, the final contract's requirements and current readiness starting in chapter one. Use the same elapsed game time across the final shifts. End the campaign at the final settlement, including a recap of delivered energy, profit, staff development and equipment acquired. Keep checkpoint autosaves and allow failed contracts to be retried from their start without losing earlier career progress.

## Playtest criteria

- Prototype a complete campaign before commissioning final artwork. Target 12–24 three-minute shifts (36–72 minutes of active operation), then revise the count from observed play time and waiting.
- Compare a shorter campaign with this version. Record voluntary retries, decisions made per shift, repeated controls, and whether players reach the final contract.
- Ask players without prompting to explain their next chapter objective, what they need for the final contract and why their most recent investment helped.
- Compare a simple revenue target with the three-shift grid reliability finale. Record whether each makes players use their trained personnel, fleet and procurement investments. Ask which version felt more like a satisfying ending.
- Test at least two viable paths to the finale, including a lower-capital procurement path and a fleet that owns an enrichment plant. Check whether both can finish, whether staffing quality matters, and whether recovery after one failed attempt remains affordable.
- Compare the final recap with the first shift's results. Test whether players recognize how their role evolved and whether they want to replay with a different fleet strategy.

Treat proposed chapter lengths, thresholds and rewards as balance parameters. Keep the chapter sequence and final objectives explicit in the campaign spec.
