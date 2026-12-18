# Which actions should the player be able to automate?

The best first candidate is a switchable turbine follower. It copies a setting the player already chose. It leaves them responsible for choosing the power target and when to change it. Test it as an optional purchase after the first profitable shift.

## Evidence from the HTML game

I simulated the [game model](../../prototype.html#L291) at commit `a9f7d35` for every possible pump fault time (255 through 344 tenths of a second into load following). Each run began at the default settings. On each tick, the scripted player set rods and turbine load to current demand, kept flow at the greater of 55 and demand, and restored the pump three seconds after the fault. The fixed-flow policy used 100 throughout. A command means a changed control setting or a pump recovery, regardless of slider distance. A decision point here means a tick with one or more manual commands.

| Policy | Manual commands | Decision points | Score range | Completed |
| --- | ---: | ---: | ---: | ---: |
| Manual | 20 | 8 | 805–829 | 90/90 |
| Turbine copies rod setting | 13 | 8 | 805–829 | 90/90 |
| Flow fixed at maximum | 16 | 8 | 843–849 | 90/90 |
| All three settings automated | 1 | 1 | 805–829 | 90/90 |

The seven repeated pairs came from startup, five demand targets and shutdown. A follower removed 35% of the commands without changing plant inputs. Identical scores follow from identical inputs. This estimates repetition, not enjoyment or human reaction time.

Repeating the runs without restoring the pump caused a trip in all 90 manual runs. With flow fixed at maximum, all 90 finished without repairs. The model gives excess pumping no cost. Test a fictional auxiliary power draw that reduces net sales at high flow before selling any flow automation. Avoid making a safety feature a paid unlock.

## Playtest

Give each tester a manual shift, then repeat with the follower available, reversing order for half the testers after a tutorial. Keep demand and fault timing identical within each pair. Record adjustments, missed changes, net earnings, overrides and periods of waiting. Ask which decisions the player still made and what they would buy instead. Keep the follower only if repeated inputs fall and players still feel responsible for output. Vary demand in later shifts to test whether players can adapt instead of memorizing a sequence.
