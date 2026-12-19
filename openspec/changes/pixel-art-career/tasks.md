## 1. Agree on the game design

- [x] 1.1 Choose Godot 4 with GDScript for Linux and Windows.
- [x] 1.1a Choose an animated plant cutaway with controls below and player-managed fuel inventory.
- [x] 1.1b Compare automation patterns and count repeated inputs in the existing game.
- [x] 1.1c Agree on the first automation purchase, how to replenish fuel and how the grid pays for output.
- [x] 1.2 Establish online handover, capped sales and loss of the completion bonus on a trip.
- [x] 1.2a Choose three-minute active shifts with a demand forecast and a 90% accepted-energy threshold for the completion bonus.
- [ ] 1.2b Finalize outage recovery and emergency fuel rules.
- [x] 1.3 Agree on the four equipment effects and auxiliary pumping costs.
- [x] 1.4 Choose a finite campaign with a final contract, cheap fuel, an enrichment investment and staff training for multiple reactors.
- [x] 1.5 Agree on staff roles, experience-dependent performance, autosave and recoverable failed contracts.
- [x] 1.5a Confirm the finite career is the first campaign within a game designed for multiple campaigns.
- [ ] 1.6 Confirm final contract scope and outage recovery mechanics after reviewing campaign research.

## 2. Make one shift playable

- [x] 2.1 Create the Godot project and export Linux and Windows builds. Verify launch on Linux and through Proton.
- [ ] 2.1b Verify the Windows build on native Windows and recheck the offline HTML game at release.
- [x] 2.1a Define campaign data and its selection entry point. Keep the first campaign’s settings separate from shared simulation rules.
- [x] 2.2 Build a repeatable three-minute demand profile with a rise, a plateau and a drop. Show current and upcoming demand alongside delivered output. Verify the pause and resume behavior.
- [x] 2.3 Connect player inputs to delayed output and plant feedback. Play through a successful shift and a trip with the same starting equipment.
- [x] 2.3a Carry plant state across two online shifts and exercise startup and shutdown in training.
- [ ] 2.3b Exercise startup and shutdown during an outage and a special contract.
- [x] 2.4 Draw the animated pixel art cutaway above the controls.
- [ ] 2.4a Playtest recognition of operating, faulted and stopped equipment.

## 3. Prove that one purchase matters

- [x] 3.1 Implement fuel purchases and track stock. Reconcile cash and fuel separately, then show fuel consumed and shift profit.
- [x] 3.1a Cap sales at demand each interval. Check bonus qualification at and immediately below 90% accepted energy. Test a trip after partial sales and update the estimated shifts of fuel remaining after a batch purchase.
- [x] 3.2 Offer the switchable turbine follower and fuel efficiency upgrade after the first profitable shift. Show price and benefit for each. Check manual override and the player’s ability to afford either option.
- [x] 3.3 Repeat the same shift with the same inputs before and after purchase. Record delivered energy, fuel expense and profit. Verify the advertised benefit and charge the purchase only once.
- [ ] 3.4 Run the [automation playtest](../../../docs/research/shift-patterns.md) before adding more automation. Check whether maximum flow is always the most profitable choice.

- [x] 3.5 Implement six-shift nominal fuel cycles, three visible fuel batches, advance orders and a dedicated offline reload screen. Verify oldest-batch replacement and emergency recovery.
- [ ] 3.6 Expand outage activities with maintenance, major equipment installation and personnel training once these systems are playable.

## 4. Expand the plant

- [x] 4.1 Complete all four equipment families. Document which conditions make each improvement useful and when another component limits its benefit.
- [x] 4.2 Add component-specific visuals for installed equipment and verify the equipment screen and plant rendering.
- [ ] 4.2a Observe players recognizing upgrades during a shift.
- [x] 4.3 Simulate multiple high-demand shifts with different purchase orders and verify the component benefits.
- [ ] 4.3a Playtest prices and purchase orders with human players.

## 4B. Expand the game experience

See [experience milestones](experience-roadmap.md) for how the new work extends the existing roadmap. Each implementation milestone will use its own feature branch.

- [x] 4B.1 Complete the design interview and update affected OpenSpec requirements.
- [x] 4B.2 Build the animated main screen, Campaign and Free Play entry points, independent New Game and Continue, starter PWR and established station scenarios, and renaming during creation and handover. Verify existing save compatibility, isolated saves, mode switching and desktop exports.
- [ ] 4B.2a Extend station naming to acquired reactors and verify it in the fleet view when fleet management ships.
- [x] 4B.3 Move shared sliders to compact contextual equipment controls. Place role cards in the reactor graphic and verify readability, actual mouse interaction, delegation and manual takeover.
- [x] 4B.4 Design three initial models per equipment family with distinct artwork and statistics. Integrate their graphics with installation and operation, and verify existing saves migrate. Verify model purchases, replacement and legacy migration with `tests/equipment_models.gd`, and inspect the catalog and manager card in the running game. Prices remain provisional for the 4B.6 balance playtest.
- [x] 4B.5 Prototype timing, pattern and diagnosis challenges with pulsing equipment indicators, Perfect/Successful/Failed outcomes, and expertise-based delegation. Verify challenge actions, pause, persistence, simultaneous events and employee ranks with `tests/operating_challenges.gd`. Inspect the interaction in the plant view. Timing and outcome effects remain provisional for the 4B.6 playtest.
- [ ] 4B.6 Playtest the revised three-minute shifts, one primary objective, escalating event difficulty and overlapping priorities. Scripted manual and Master comparisons and provisional pricing decisions are recorded in [shift balance](../../../docs/research/shift-balance.md) and verified by `tests/shift_balance.gd`. Human playtests of comprehension, attention, preference and pacing remain pending before final balance decisions and fleet management.

## 4C. Expand accessibility and atmosphere

- [x] Define and implement Educational mode alongside the guided tutorial. Five individually selectable conceptual lessons with pause and reset.
- [x] Design and verify animated blue Cherenkov glow in the operating plant.
- [x] Compose three looping relaxed 8-bit dub tracks, a frenetic emergency track and a cheerful title theme, and verify state-based playback transitions.
- [x] Implement direct keyboard operation with clickable or tappable role-card regions and verify equivalent adjustment actions. The prototype comparison selected direct shortcuts. Automated verification: `tests/accessibility_atmosphere.gd`. Native phone testing remains future work.
- [x] Rename the displayed currency to fermis (Ƒ).

## 5. Prove delegation and fleet management

See the [Milestone 5A staffing plan](staffing-plan.md) for the first playable staffing slice.

- [x] 5.1 Prototype role-based hiring and training. Delegate turbine and reactor operation first, then test manager coordination.
- [x] 5.1a Implement bounded experience gains from completed work and supervised training, with consistent protective behavior. Test a newly qualified employee against an experienced employee under identical demand.
- [x] 5.1c Implement all six role bonuses, independent delegation and complete-crew autonomy on one plant. Verify promotion and adaptation progression.
- [x] 5.1d Implement full autonomy and revise staff prices. Replace sampled shift delivery quotas with expertise-based response timers and command accuracy, including Manager coordination, supervised low-fuel operation and saved pending actions. Verify measured crew delivery against the 50%/70%/85% targets using `tests/autonomy_balance.gd`.
- [ ] 5.1b Delegate the existing reactor to assigned personnel while manually operating a second one. Test vacancies and manual takeover.
- [ ] 5.2 Compare manual and delegated shifts under matching profiles. Record time spent on repetitive tasks, interventions, net profit and player understanding.
- [ ] 5.3 Add a fleet overview, team assignments and notifications. Enable the small-fleet Free Play start. Test two simultaneous faults and crew shortages.
- [ ] 5.4 Add a distinct advanced reactor and a qualification path so its operation introduces new decisions.

## 6. Add fuel supply and campaign finale

- [ ] 6.1 Balance low fuel expenses against staff, upkeep and capital costs.
- [ ] 6.2 Add the enrichment plant investment as abstract civilian fuel procurement capacity. Compare purchased service and owned service costs at one and multiple reactors.
- [ ] 6.3 Prototype the complete six-chapter campaign with provisional prices and art. Compare a short campaign with the proposed 12–24 shifts.
- [ ] 6.4 Compare a simple revenue-target finale to a three-shift grid reliability finale. Verify that staff qualifications, fleet expansion and fuel procurement matter and both owned-enrichment and contracted-service paths work.
- [ ] 6.5 Implement the selected final contract, its success conditions and career recap.

## 7. Finish the first playable career

- [ ] 7.1 Verify progression across shifts, including the agreed recovery path after an unsuccessful shift.
- [x] 7.1a Implement local campaign autosaves for the starter campaign after shift settlement and management transactions. Verify reload and transaction persistence.
- [ ] 7.1b Extend independent local campaign autosaves after shift settlement and management transactions. Simulate interruption, restart and retry, verifying cash, experience, inventory, assignments and contract results are restored exactly once.
- [ ] 7.2 Give a new player a build. Check whether they can explain the fuel bill, choose an upgrade and identify its effect without developer guidance.
- [ ] 7.3 Package Linux and Windows builds and document how to launch them. Complete a shift on each platform without the editor installed and verify that the HTML edition remains accessible.
