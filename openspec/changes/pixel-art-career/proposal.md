## Why

The HTML game ends each shift with a score. The pixel art edition gives the operator a reason to care about the next shift. Can the player earn enough after fuel expenses to improve the plant, then see the purchase pay off while controlling output?

## What Changes

- Develop a separate pixel art game alongside the playable HTML edition.
- Show the whole plant in an animated pixel art cutaway with controls below it.
- Carry the live plant across normal shifts. Pay for accepted electricity and award a separate completion bonus.
- Let players buy fuel in batches between shifts and forecast when their supply will run out.
- Offer a switchable turbine follower and a fuel efficiency improvement as competing first purchases.
- Let the player reinvest earnings in steam generators, reactor pressure vessels, turbines and switchyards.
- Make the effect of a purchase observable during subsequent shifts.
- Keep fuel cheap and make enrichment plant ownership a late-game investment in fuel supply.
- Hire and train teams to operate established reactors while the player takes on more advanced ones.
- Deliver the first finite campaign with a final contract, using game systems shared by future campaigns.
- Add a main screen and Free Play alongside Campaign, allow station renaming, position crew cards in the reactor graphic, and expand equipment graphics to distinguish models.
- Revisit and playtest the shift mechanics before further fleet expansion. Track any changes in the affected requirements.

## Capabilities

### New Capabilities

- `plant-operation`: Control output and read the state of the plant through pixel art and instruments.
- `shift-economy`: Account for revenue, fuel expenses and available funds.
- `plant-upgrades`: Purchase equipment improvements and carry their effects into later shifts.
- `fleet-career`: Train teams, delegate reactor operation, expand the fleet and complete a final contract.
- `fuel-supply`: Invest in enrichment service capacity to improve the fleet’s fuel procurement.

### Modified Capabilities

None. The HTML edition has no existing OpenSpec specifications.

## Impact

The new edition needs its own playable entry point, art assets and progression model. The current HTML game remains available through GitHub Pages. The first playtest should compare two shifts under the same demand profile, with one equipment purchase between them.
