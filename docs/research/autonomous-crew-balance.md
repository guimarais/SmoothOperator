# Autonomous crew performance and balance

Proposed delivery targets for complete crews, measured as accepted energy divided by requested energy across an entire shift: Apprentice 45%, Senior 70%, Master 95%. The initial proposal specifies a normal distribution with a 5 percentage point standard deviation for Apprentices. The analysis below assumes the same spread at every rank and an equal-weight mean for mixed crews. The user approved these settings.

## Current economy

Coastal Station's starter profile pays up to 1,090 credits for energy. The higher-demand profile pays up to 1,300. Upkeep is 220 per full shift. The starter fuel expense is about 59 credits at full target delivery. A 100-credit completion bonus requires at least 90% accepted energy.

Approximate starter-shift profits with full six-person crews, assuming fuel expense scales with delivered energy and the crew finishes online:

| Crew | Mean coverage | Current wages | Expected profit | Proposed wages | Expected profit |
| --- | ---: | ---: | ---: | ---: | ---: |
| Six Apprentices | 45% | 300 | −56 | 120 | +124 |
| Six Seniors | 70% | 600 | −98 | 240 | +262 |
| Six Masters | 95% | 1,200 | −356 | 390 | +454 |

These are first-order estimates. The Master row ignores minor clipping at 100%, and assumes the 90% completion threshold is met about 84% of shifts. Actual fuel consumption, equipment capacity and incidents change realised earnings. With current wages and the proposed performance curve, even the most expensive crew loses money on the starter station. With lower wages, delegation earns a positive return and higher expertise improves it. Manual operation should remain more profitable per plant in the early career.

Promotion costs also need reconsideration. At the proposed wages, upgrading a full crew from Apprentice to Senior improves estimated profit by 138 credits per shift, and upgrading from Senior to Master adds around 192. Current promotion costs (1,800 and 3,600 per crew) take roughly 13 and 19 operating shifts to recover, before training. Suggested playtest prices of 100 and 180 credits per employee reduce payback to around four and six shifts, excluding training.

## Accepted behavior

Sample a single shift-level performance target from a bounded normal distribution, with mean equal to the arithmetic average of the six role ranks after adaptation. For example, three Apprentices and three Masters average 70%. Cap performance between zero and 100%. Use this as a fictional autonomous dispatch objective within the normal plant simulation, preserving equipment limits and protective behavior. Persist the sampled value when saving so resuming a shift does not reroll it. Realised delivery may fall short during faults or equipment constraints.

Full autonomy requires all six assigned employees qualified for the plant type, available and in autonomous mode; no minimum rank is needed. The plant must be online and have adequate fuel for the planned shift. A trip, unresolved event requiring manual intervention, outage, or unavailable employee stops unattended operation. Routine faults that the team can handle remain part of autonomous operation.

Automated sampling of 10,000 draws per rank and a mixed crew produced means of 45.02%, 70.02%, 94.62% and 70.02%. The capped Master distribution has a smaller observed spread of 4.29 percentage points. Actual enjoyment and the budget curve require human playtests.
