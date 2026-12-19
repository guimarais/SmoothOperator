# Shift balance comparison

These provisional results use the combined equipment catalog and operating challenge work. Run `tests/shift_balance.gd` to reproduce them. Each simulation starts with entry equipment and full fuel. The manual policy follows each demand change immediately, starts the pump repair immediately and completes every challenge perfectly. The delegated policy assigns six Masters and samples the full-crew delivery target with the shift number as the random seed. Both use the same demand profile, fault and event schedule. Manual reaction time and attention costs are idealized.

| Shifts | Manual coverage | Master coverage | Manual profit | Master profit |
| --- | --- | --- | --- | --- |
| 1–3 | 95.01–95.02% | 90.69–93.46% | 856.58–856.74 cr | 421.86–450.60 cr |
| 7–9 | 92.27–92.29% | 89.83–92.13% | 1012.31–1012.58 cr | 491.87–620.48 cr |

Both policies completed all six runs. Every manual run exceeded 90% coverage and the paired Master run. One Master run fell below 90% and lost the completion bonus. Master wages are included in profit. The starter profile presents two events, while the later profile presents three with an overlap. Tests verify the overlap and exercise all three challenge types.

The 180-second shift, 90% delivery objective, two-event introduction and later overlap remain the current pacing baseline. Major capacity models cost 450 credits and the turbine efficiency model costs 150 credits. One ideal manual starter shift earns enough profit to buy either, and one major purchase leaves funds for fuel. These prices remain provisional until human playtests measure reaction time, comprehension, idle time, preference and the frequency of missed challenges. This scripted comparison does not establish that the current pacing or prices feel balanced to players.
