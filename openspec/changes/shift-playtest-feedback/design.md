## Context

Parent change: `pixel-art-career`. A player reported that the introductory single-station shift felt quiet. The existing tutorial, event schedule, staff rewards, operating layout and save model are being revised. Prices, event frequency and benefits remain provisional until playtested.

## Decisions

### Crew planning

Before each shift the player chooses each available employee's Assist or Auto mode and reviews readiness. The first milestone supports one station; fleet support will later start all participating stations together. A player can take over Auto immediately during a shift, but can assign or restore Auto only during planning. The Manager's planned mode determines eligibility for the shift: an Assist Manager earns 1%/2%/5% of positive profit after normal expenses, shown separately; an Auto Manager selects the target and speeds other staff's responses by the existing expertise-dependent amount. Taking over an Auto Manager stops its Auto benefits and cannot earn an Assist bonus for that shift. Existing saves retain progress and enter planning before their next shift; an in-progress saved shift resumes without resetting it.

### Operating view and staff

Operator, AuxOp and Turbineer occupy most of the available operating width. Place Maintenance and Electrician event presentations on the right, shrink the bottom row and reserve left-side space for future station switching. Remove staff names in all displays but retain expertise, experience, training and role identity. Existing portraits are placeholders until the player supplies reference images. Maintain manual controls and accessibility.

### Events and reloads

The player handles Maintenance and Electrician events without assigned staff. In Assist, available personnel extend the response window by 2%/5%/10% by expertise, adjusted for adaptation, and make their interaction easier. Auto personnel respond after expertise-based delays and retry after failure; the player may take over. A pump fault impairs cooling until successfully diagnosed and repaired. A grid fault limits export until resynchronized using a dial held within a target range for three consecutive seconds; leaving the range resets the timer. Support mouse, keyboard and touch, and optional motion input disabled by default where supported. Introductory career shifts sample one or two event types and timings; later shifts may add and overlap events. Tutorial demonstrates both. These schedules and numerical effects are provisional.

A nominal fuel cycle lasts about six shifts, with actual endurance dependent on consumption. Reloads and major installations happen during outages; other planned outages remain possible. Available Maintenance personnel discount eligible installations made after refuelling by 2%/5%/10%; available Electricians reduce upkeep for the next shift after reload by the same rates. Both bonuses apply in either mode, adjusted for adaptation. The following shift displays the saving and it applies once.

### Tutorial and saves

Alfredo, a cat wearing a hardhat, guides stages covering objective and demand, controls, events and results, followed by unguided practice. Pause while explaining; run the simulation when showing results. Block unrelated actions but leave pause, accessibility and exit available. Tutorial is separate from career progress.

Campaign and Free Play keep separate rolling histories of five autosave snapshots, selectable on Continue; newest loads by default. Migrate existing saves without loss. Starting a new game warns before replacing that mode's history and never affects the other mode.

### Round 1 playability review

Make minigames conspicuous with labeled buttons, countdowns and icons: Maintenance amber and Electrical blue, critical warnings red. Audit screen layouts including smaller viewport sizes. Keep normal music rotating across shifts and resume interrupted tracks after emergencies; allow skipping a normal track.

Fuel is purchased immediately between shifts for 350 Ƒ per bundle. During an outage, the price is 700 Ƒ. Each station can store up to three fresh bundles apart from the three installed. Reload replaces the oldest (any when tied), consumes one fresh bundle and adds one spent bundle. A required emergency purchase can be made on credit. Consumed fuel affects endurance only. Each spent bundle costs 10 Ƒ per subsequent operating shift in storage upkeep. Enrichment halves both fuel prices. A fleet geological repository eliminates storage upkeep; prices are provisional.

Alfredo guides eight individually playable levels: orientation, reactor, coolant, turbine, both equipment events, crew and planning, fuel and refuelling, and a complete practice shift. Each introduces controls step by step.

### Ancillary infrastructure

Adopt the [EDF-inspired catalog](../../../docs/research/edf-ancillary-structures.md). Six station infrastructure purchases have distinct pixel-art sprites and fixed colors in this order: Maintenance workshop (#1f77b4), Electrical resilience (#ff7f0e), Simulator facility (#2ca02c), Spare parts warehouse (#d62728), Spent fuel storage expansion (#9467bd), Enhanced cooling reserve (#8c564b). The station sidebar displays six fixed grey or colored indicators in a single row inside each station card directly below the name, with identifiable tooltips. Each compact card identifies its station by name alone, without an ordinal number. A dedicated station infrastructure screen shows unowned buildings grey and owned buildings colored.

A separate fleet infrastructure screen offers Enrichment plant, Deep Geological Repository, Personnel Centre, Fuel logistics centre, Electricity trading office and Central equipment service centre. All structures are optional, have one tier, automatically apply benefits, and are purchased between shifts. Fleet structures cost approximately five to ten times plant structures. Benefits, prices and unlock conditions remain provisional. The research note records deferred alternatives.
