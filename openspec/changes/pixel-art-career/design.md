## Context

Smooth Operator is the current working title. If legal issues require a change, the alternative title is **PWR**, pronounced “Power”.

The [HTML prototype](../../../prototype.html) scores standalone runs. The [desktop edition](../../../docs/adr/0001-godot-desktop.md) adds a career in which the plant, equipment and fuel outlast each shift.

## Goals / Non-Goals

Make the game fun and minimalist, with an approachable operating loop and a dedicated Educational mode alongside the guided tutorial. Give the player control over output, a reason to avoid wasted fuel and a meaningful choice between reducing repetitive work and improving margins. Keep the existing web edition playable independently.

## Decisions

### Campaign structure

Smooth Operator is a game with multiple campaigns. The six-chapter PWR-to-fleet progression is the first campaign. Keep its chapters, starting assets and staff, unlock conditions, demand profiles and final contract as campaign data. Plant simulation, staffing, purchasing, fuel accounting and persistence are shared game systems. Campaign progress is stored separately so completing the first campaign can lead to selecting another. The first release contains one campaign and Free Play. The animated main screen provides Campaign, Free Play, Educational mode, Tutorial, Settings and Quit. Campaign and Free Play each have independent saves and New Game and Continue options. Free Play supports indefinite operation, earnings, training, purchases and expansion without a final contract. It offers starter PWR, established staffed station and small fleet starting scenarios, with the fleet start available once fleet support ships. A station has its own editable name when created or acquired and during handover, starting with Coastal Station as the default. Campaign identity and station name are separate.

### Shift loop

Start with a tutorial covering startup and shutdown. Each normal shift lasts 180 seconds of active play. Pausing freezes the plant, clock, fuel consumption and sales. Show the animated plant cutaway above the controls, with current and upcoming demand, delivered output, stock and estimated fuel endurance visible. Locate clickable crew position cards near the corresponding equipment, with information and delegation controls. The hands-on shift loop uses compact direct controls beside the related equipment in a minimalist plant view. Clicking equipment or a role card shows its current responsibility and personnel information. Each role can be delegated independently, and manual takeover preserves its current setting. Equipment needing attention displays a pulsing icon. Challenges can yield Perfect, Successful or Failed outcomes with visible plant consequences. Autonomous personnel perform challenges for their roles according to expertise. Difficulty grows across the campaign. Prototype timing, pattern and diagnosis challenges in the cutaway, initially one or two per shift. Show one primary objective in a compact visual indicator. Overlapping events require the player to prioritize their actions. Skilled manual play should consistently outperform a Master crew. At [handover](../../../docs/adr/0002-continuous-career.md), show sales, bonus, fuel expense and profit. Allow reload orders and upgrades before resuming from the previous plant state. Reset the contract clock and shift totals only. Outages and special contracts can interrupt that sequence.

### Educational mode

Educational mode is a separate, self-paced experience accessible from the main screen. Players can explore the plant and learn how its systems work. The tutorial is the guided introduction to playing the game. Players can pause the simulation, inspect equipment and explore explanations without economic or time pressure. Topics include criticality, reactivity, the void coefficient and related reactor-physics concepts. Provide individually selectable lessons with simplified, scientifically accurate interactive demonstrations and graphs. Include neutron moderation among the initial topics. The initial lessons cover criticality, reactivity, neutron moderation, negative void feedback in a PWR, and plant energy transfer. Their graphs show qualitative trends and omit engineering-scale numerical predictions. References: [NRC reactor concepts](https://www.nrc.gov/cdn/legacy/reading-rm/training/reactor-concepts-training-course.pdf), [DOE reactor handbook](https://www.energy.gov/documents/doe-hdbk-1019-93vol2), and [DOE nuclear reactor overview](https://www.energy.gov/ne/articles/nuclear-101-how-does-nuclear-reactor-work).

### Visual identity and soundtrack

The operating reactor core and other appropriate areas shall show a stylized blue Cherenkov glow that reflects operating state, varies in intensity with reactor power and gradually fades after shutdown. A cheerful, energetic 8-bit title theme loops on the main menu. The soundtrack also includes three relaxed, looping 8-bit dub-style compositions and a frenetic track for emergencies. Rotate the relaxed tracks during normal play. Serious plant warnings trigger the frenetic track. Return to relaxed music when conditions stabilize. The glow is rendered within the core coolant region. The emergency soundtrack triggers when the operating plant has a pump fault or reaches its existing heat or pressure warning threshold of 75 game units. Normal tracks rotate in order and the emergency track repeats while the warning persists. Settings provide a persistent music toggle.

### Alternative controls

Explore an optional keyboard control scheme that can translate to future phone touchscreens. Prototype interactions using clickable or tappable regions of existing role cards, without additional on-screen control buttons. The selected scheme uses direct keyboard shortcuts and clickable or tappable regions of each role card. Each region adjusts that role’s control directly, with no extra adjustment buttons. The keyboard pairs are Q/W for rods, A/S for coolant, Z/X for turbine load, C/V for export and T/Y for the crew target. Pointer and touch regions use the same adjustment path. The prototype compared direct shortcuts, card selection and swipe gestures (`prototype/direct-card-controls`, `control-scheme-prototype.html`).

### Operating challenge prototype

Each introductory shift presents two events at 35 and 110 seconds. From shift seven the second event moves to 75 seconds and a third appears at 80 seconds, creating an overlap. Events rotate through timing, a three-color pattern and diagnosis. Their pulsing markers open compact interactions in the plant view while the simulation continues. Each expires after 20 active seconds. A Perfect result temporarily increases available output by 3% for 15 seconds, a Successful result maintains normal output, and a Failed result reduces output by 5% for 15 seconds. Output remains subject to export limits. Concurrent effects add together. The Operator, Turbineer and Electrician respectively handle the three event types when delegated. Their rank and adaptation determine response time, and their rank determines the success rate. Autonomous actions produce Successful or Failed outcomes, leaving Perfect outcomes available to skilled manual play. Active events, progress, effects and results are saved. These timings and effects are provisional for the 4B.6 balance playtest.

### Shift balance

The primary objective is to deliver at least 90% of requested energy, shown beside the live delivery meter. A scripted comparison of ideal manual operation and delegated Master crews is recorded in [shift balance](../../../docs/research/shift-balance.md). The present prices and three-minute pacing remain provisional pending human playtests.

### Economy

The fictional currency is the fermi (plural fermis), displayed with the stylized capital F symbol **Ƒ**. Monetary values and game balance are unchanged by the naming change.

For each interval multiply the lesser of requested and delivered power by interval duration and the sale price. Accumulate sales and deduct consumed units from inventory as the reactor runs. Award the completion bonus when the player finishes the full shift online without a trip and supplies at least 90% of requested energy, measured using accepted energy accumulated over the shift. A trip ends the shift with accrued sales and no bonus. A purchase reduces cash and increases stock. Consuming prepaid fuel reduces core endurance without a further purchase expense. The Round 1 feedback design adds recurring spent fuel storage upkeep.

Example with fixed illustrative prices: start with 100 fermis and two units, buy three at 10 each, consume three, earn 80 including any bonus. Close with 150 cash, two units and 50 profit.

### Refuelling

The starter PWR begins with three fresh fuel batches. A nominal cycle lasts six three-minute shifts (18 months of fictional game time). Actual reactor power and efficiency affect the cycle endurance. A refuelling outage replaces only the oldest batch, retaining the age of the other two. The core is shown as three colour-coded groups.

Purchase a fresh bundle instantly between shifts for 350 fermis, or during an outage for 700 fermis. A station can store three fresh bundles. Each reload creates one spent bundle, charged 10 fermis per subsequent operating shift. Fuel shortages can be recovered on credit. See the [Round 1 feedback design](../shift-playtest-feedback/design.md) for the infrastructure discounts. The outage takes place at handover with the plant offline and no electricity sales. In later milestones it also provides a maintenance, major upgrade and training window. Fleet outages can be staggered.

### Equipment improvements

| Equipment | Improvement |
| --- | --- |
| Steam generator | Better heat transfer |
| Reactor pressure vessel | Higher thermal capacity |
| Turbine | Better fuel economy per unit of electricity sold |
| Switchyard | Higher export limit |

The equipment catalog offers three distinct models per family: entry-level, efficiency-focused and capacity-focused, with different capacity, efficiency, price and artwork. The prototype’s first equipment prices are 450 fermis for the vessel, steam generator and switchyard, and 150 for turbine efficiency. Major installations require a planned offline outage. Starting in shift seven, the higher demand profile gives expanded capacity a practical benefit. An installed vessel raises the fictional power ceiling from 88 to 100. The steam generator increases the transfer ceiling from 90 to 102 and reduces heat. The switchyard increases its export ceiling from 82 to 100. The turbine reduces fuel consumption by 20%.

Each family starts with its entry model. Vessel models cost 100/350/450 fermis and offer 88 capacity, 88 capacity with 8% less fuel, or 100 capacity. Steam models cost 100/350/450 and offer 90 transfer, 90 transfer with reduced heat, or 102 transfer with reduced heat. Turbine models cost 75/150/300 and offer standard output, 20% less fuel, or 5% more generation. Switchyard models cost 100/350/450 and offer 82 export, 82 export with half electrical losses, or 100 export. Model replacement costs the full price, including a return to the entry model. Turbine changes use the existing handover purchase limit. Existing upgraded vessels, steam generators and switchyards migrate to capacity models, and existing efficient turbines migrate to the efficiency model. All other legacy equipment migrates to entry models. Prices and effects are provisional for playtesting.

The manager card sits below the plant illustration alongside the output and demand indicators. Upcoming demand remains visible above the card.

Pump operation consumes part of generated electricity. Calculate sales from net output. Expose both gross and net output in the interface.

### Progression

After the first profitable shift offer the follower and fuel efficiency upgrade. The follower copies the operator’s command and can be disengaged. It never chooses a target based on demand. Reuse the same demand profile for the [paired playtest](../../../docs/research/shift-patterns.md). The [comparison with other games](../../../docs/research/automation.md) explains why the first purchase follows manual experience.

### Fuel and fleet expansion

Fuel inventory remains a strategic supply concern and is priced cheaply relative to operating expenses. Staff wages, upkeep and capital purchases give savings other uses. The [EIA operating-expense data](https://www.eia.gov/electricity/Annual/table.php?t=epa_08_04.html) provides an economic reference for the balance.

An enrichment plant is a late-campaign purchase. Represent it as a commercial facility that provides enrichment services for civilian fuel procurement at an operating cost, with capacity, lead time and contracted fuel fabrication. Model it through abstract service and inventory transactions. Assess its benefit across an entire fleet.

The campaign progresses from manual shifts to assisting controls, hiring and training teams, delegating operation of an existing reactor, and running multiple reactors including advanced designs. A final contract concludes the campaign. The player can focus on the next reactor while qualified crews run established ones. Test crew training and fleet management before building the full campaign. See the [team progression research and playtest gates](../../../docs/research/team-progression.md).

### Plant roles and experience

The six plant roles each have one slot. Hire Apprentices for 250 fermis, develop Seniors after three worked shifts and one training shift, and develop Masters after six additional worked shifts and two training shifts. Promotion costs 100 and 180 fermis. Wages are 20, 40 and 65 fermis per shift respectively, including training, adaptation and outages.

The player independently chooses manual assistance or autonomous operation for each role. Manual bonuses scale with expertise at 5%, 10% and 20%. Autonomous reactions use a randomly sampled delay of 10–15 seconds for Apprentices, 5–10 seconds for Seniors and 1–5 seconds for Masters. Sample a timer when an operating target changes, a fault occurs or a challenge becomes available. Employees respond independently to the latest relevant target without stacking a Manager delay on top of their own. An available Manager in Assist or Auto reduces the other employees’ response times by 5%, 10% or 20%, adjusted for adaptation. Auto also follows grid demand while Assist leaves target selection to the player. Without a Manager, autonomous employees follow grid demand, with an explicit player target override until the next demand change. Expertise affects command accuracy and challenge success. Pending response timers and random state persist across pause and saves. The operating model determines actual delivery from delayed, imperfect commands and equipment limits. Five-role crews without a Manager target measured average delivery of about 50%, 70% and 85% by expertise. Crew response speed becomes increasingly important as the player manages multiple stations and must distribute their attention across simultaneous demand changes, faults and challenges. Fleet playtests should verify the value of expertise and Manager coordination under competing station demands. Full unattended operation requires all six qualified and available roles delegated, an online plant, sufficient fuel and no unresolved fault requiring manual intervention. Insufficient fuel prevents unattended operation but supervised shifts continue with a visible warning and delegated roles still responding. Protective behavior is consistent. See [crew response balance](../../../docs/research/crew-response-balance.md).

Qualified personnel can transfer between plants with a temporary proficiency penalty of 30%, 20% and 10% during the first three worked shifts. Expertise and experience persist. New role or reactor-type qualifications require appropriate training.

See the [staffing plan](staffing-plan.md) for role-specific bonuses, interface rules, pricing, implementation order and acceptance checks. Use the paired playtests to revise balance values.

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

Settle the exact outage and depleted-stock recovery mechanics, and confirm the final contract and its success conditions. Balance training cost, duration and experience progression through playtests. The approved [game experience roadmap](experience-roadmap.md) defines the replacement interface and milestones. Equipment statistics, challenge timing and difficulty, Free Play starting budgets and later contract objectives will be tuned in the corresponding implementation milestones.
