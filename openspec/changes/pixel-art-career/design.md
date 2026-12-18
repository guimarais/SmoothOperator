## Context

The [HTML prototype](../../../prototype.html) scores standalone runs. The [desktop edition](../../../docs/adr/0001-godot-desktop.md) adds a career in which the plant, equipment and fuel outlast each shift.

## Goals / Non-Goals

Give the player control over output, a reason to avoid wasted fuel and a meaningful choice between reducing repetitive work and improving margins. Keep the existing web edition playable independently.

## Decisions

### Campaign structure

Smooth Operator is a game with multiple campaigns. The six-chapter PWR-to-fleet progression is the first campaign. Keep its chapters, starting assets and staff, unlock conditions, demand profiles and final contract as campaign data. Plant simulation, staffing, purchasing, fuel accounting and persistence are shared game systems. Campaign progress is stored separately so completing the first campaign can lead to selecting another. The first release contains one campaign.

### Shift loop

Start with a tutorial covering startup and shutdown. Each normal shift lasts 180 seconds of active play. Pausing freezes the plant, clock, fuel consumption and sales. Show the animated plant cutaway above the controls, with current and upcoming demand, delivered output, stock and estimated fuel endurance visible. At [handover](../../../docs/adr/0002-continuous-career.md), show sales, bonus, fuel expense and profit. Allow reload orders and upgrades before resuming from the previous plant state. Reset the contract clock and shift totals only. Outages and special contracts can interrupt that sequence.

### Economy

For each interval multiply the lesser of requested and delivered power by interval duration and the sale price. Accumulate sales and deduct consumed units from inventory as the reactor runs. Award the completion bonus when the player finishes the full shift online without a trip and supplies at least 90% of requested energy, measured using accepted energy accumulated over the shift. A trip ends the shift with accrued sales and no bonus. A purchase reduces cash and increases stock. Consuming prepaid fuel reduces profit without a second cash deduction.

Example with fixed illustrative prices: start with 100 credits and two units, buy three at 10 each, consume three, earn 80 including any bonus. Close with 150 cash, two units and 50 profit.

### Refuelling

The starter PWR begins with three fresh fuel batches. A nominal cycle lasts six three-minute shifts (18 months of fictional game time). Actual reactor power and efficiency affect the cycle endurance. A refuelling outage replaces only the oldest batch, retaining the age of the other two. The core is shown as three colour-coded groups.

Order a replacement batch at least one operating shift before the outage. Advance purchases cost 354 credits, with a 25% premium for immediate emergency supply. Fuel shortages can be recovered on credit. The outage takes place at handover with the plant offline and no electricity sales. In later milestones it also provides a maintenance, major upgrade and training window. Fleet outages can be staggered.

### Equipment improvements

| Equipment | Improvement |
| --- | --- |
| Steam generator | Better heat transfer |
| Reactor pressure vessel | Higher thermal capacity |
| Turbine | Better fuel economy per unit of electricity sold |
| Switchyard | Higher export limit |

The first equipment prices are 450 credits for the vessel, steam generator and switchyard, and 150 for turbine efficiency. Major installations require a planned offline outage. Starting in shift seven, the higher demand profile gives expanded capacity a practical benefit. An installed vessel raises the fictional power ceiling from 88 to 100. The steam generator increases the transfer ceiling from 90 to 102 and reduces heat. The switchyard increases its export ceiling from 82 to 100. The turbine reduces fuel expense by 20%.

Pump operation consumes part of generated electricity. Calculate sales from net output. Expose both gross and net output in the interface.

### Progression

After the first profitable shift offer the follower and fuel efficiency upgrade. The follower copies the operator’s command and can be disengaged. It never chooses a target based on demand. Reuse the same demand profile for the [paired playtest](../../../docs/research/shift-patterns.md). The [comparison with other games](../../../docs/research/automation.md) explains why the first purchase follows manual experience.

### Fuel and fleet expansion

Fuel inventory remains a strategic supply concern and is priced cheaply relative to operating expenses. Staff wages, upkeep and capital purchases give savings other uses. The [EIA operating-expense data](https://www.eia.gov/electricity/Annual/table.php?t=epa_08_04.html) provides an economic reference for the balance.

An enrichment plant is a late-campaign purchase. Represent it as a commercial facility that provides enrichment services for civilian fuel procurement at an operating cost, with capacity, lead time and contracted fuel fabrication. Model it through abstract service and inventory transactions. Assess its benefit across an entire fleet.

The campaign progresses from manual shifts to assisting controls, hiring and training teams, delegating operation of an existing reactor, and running multiple reactors including advanced designs. A final contract concludes the campaign. The player can focus on the next reactor while qualified crews run established ones. Test crew training and fleet management before building the full campaign. See the [team progression research and playtest gates](../../../docs/research/team-progression.md).

### Plant roles and experience

The player can initially cover each role personally. Hired personnel have qualifications and experience, with performance improving through supervised practice and completed shifts. A role vacancy returns responsibility to the player. The Manager can coordinate assigned personnel, and the player can always take over a role.

| Role | Responsibility | Experience benefit |
| --- | --- | --- |
| Manager | Coordinate operating targets, assignments and alerts | Better prioritization and fewer unnecessary interruptions |
| Operator | Follow the chosen reactor output target | More accurate adjustments and less settling time |
| Turbineer | Match turbine output to available generation and targets | More consistent output and fewer unnecessary adjustments |
| AuxOp | Manage coolant and other auxiliary settings | Lower auxiliary power consumption while maintaining stable game gauges |
| Electrician | Manage net export and grid allocation | More reliable tracking of the assigned demand |
| Maintenance | Coordinate minor repairs and scheduled upkeep | Shorter repair times and longer equipment availability |

Training grants fictional reactor-type and role qualifications. Experience increases through assigned shifts rather than repeated visits to a training screen. A newly qualified staff member can operate a role, but higher experience improves performance within bounded ranges. Protective behavior is consistent at all experience levels. Show expected performance, wages, availability and training progress when assigning staff.

Initial playtest: hire one Turbineer, then an Operator, then a Manager. Compare routine actions, intervention frequency and profitability with the manual shift. Introduce the remaining roles only as their associated station mechanics become playable. Advanced reactor types provide a fresh manual challenge and require relevant training for delegation.

### Persistence and recovery

Autosave after each completed shift, purchase, hiring decision, training payment and assignment change. A failed contract preserves earned sales and accumulated career progress, and the player can recover and attempt it again. A resumed campaign restores the last committed plant, personnel, inventory, cash, contract and progression state. Transactions must be stored together with their effects to avoid applying a payout or purchase twice.

### Proposed campaign finale

Prototype the first campaign with six chapters and two to four shifts each (12–24 shifts, 36–72 minutes of active operation). Each chapter has an advancement objective. Show the final contract and its prerequisites from the beginning.

| Chapter | Advancement objective |
| --- | --- |
| First shift | Complete a qualifying starter PWR shift |
| Improve the plant | Buy one improvement and meet a more variable demand profile |
| Hand over | Qualify staff and complete a shift with a delegated role |
| Expand the fleet | Meet a shared contract using two reactors |
| Modernize | Bring an advanced reactor online and secure the fleet fuel supply |
| Grid reliability contract | Supply the grid across three linked shifts, including forecast demand changes and a simulated equipment interruption |

The proposed finale requires at least 90% cumulative accepted energy, adequate fuel stock and nonnegative closing cash. Multiple equipment and procurement strategies must be viable, including owned enrichment and contracted services. Show a final recap comparing performance and staff development with the first shift. These parameters are provisional until the campaign playtest confirms their value. See [campaign finale research](../../../docs/research/campaign-finale.md).

## Risks / Trade-offs

- Full automation left one manual action in the prototype experiment. Measure waiting time before introducing additional automation.
- Maximum pump flow currently has no downside. Compare net earnings under different pump policies before setting upgrade prices.
- A very small first profit could make both upgrades unaffordable. Check the lowest qualifying balance when tuning starting funds and prices.
- Post-trip recovery must preserve prior sales without allowing the player to claim them twice.

## Open Questions

Settle the exact outage and depleted-stock recovery mechanics, and confirm the final contract and its success conditions. Balance training cost, duration and experience progression through playtests.
