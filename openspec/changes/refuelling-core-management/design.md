## Design

The starter core contains nine individual positions; the core model also supports 16 and 25. Each position contains a continuous usage fraction or an empty marker, and displays Fresh, Used or Old. The vessel view is accessible at handover, supports selecting two positions to swap during an outage, and installing fresh inventory into a selected position. Empty positions reduce output capacity by occupied/total and increase remaining fuel usage by its reciprocal. Empty cores require an outage before operation. The layout bonus is 0–5% and decreases proportionally with empty positions; it improves fuel endurance. The per-bundle and scoring rules are fictional.

Fresh storage begins at five and a station purchase increases it to ten. Fuel prices and fleet modifiers remain as before. Outages cost a provisional 300 Ƒ before available Manager, Electrician and Maintenance discounts of 1/2/5 percentage points adjusted for adaptation; payroll is separate. The previous installation and next-shift-upkeep reload benefits are removed. A refuelling outage consumes one shift and advances staff training.

Up to three interest-free emergency loans cover required outage work and the minimum fuel needed to return an empty core to operation. Each is due at the end of the next operating shift after settlement; if cash cannot cover repayment, show game over. Optional purchases cannot use credit. Save state includes core, storage, loan and game-over state; legacy saves migrate deterministically, preserving existing fuel endurance and inventory.

Prototype branch: `feature/refuelling-outage-prototype` at `95e5e37`. Research: `docs/research/fuel-replacement.md`. Prices, scoring and timing remain provisional for human playtesting.

This change supersedes the earlier three-bundle inventory and reload rules in `pixel-art-career` and `shift-playtest-feedback`, including the previous Maintenance installation discount and Electrician next-shift upkeep discount. It preserves those parent changes' unrelated operating and staffing requirements.
