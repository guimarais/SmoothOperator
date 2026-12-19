# Crew response balance

Playtesting revealed that autonomous employees could adjust controls immediately at shift start. Low fuel could also stop fully delegated shifts from starting or progressing. Response timers and supervised low-fuel operation replace those behaviors, and the sampled shift-level delivery quota has been retired.

| Crew expertise | Base response delay | Without Manager | With same-rank Manager |
| --- | --- | --- | --- |
| Apprentice | 10–15 s | 51.82% | 52.12% |
| Senior | 5–10 s | 70.28% | 70.68% |
| Master | 1–5 s | 85.06% | 85.57% |

Each result is the mean of twenty complete starter shifts with entry equipment, identical initial state and deterministic seeds 1–20. All 120 shifts reached handover. The same-rank Manager is autonomous and reduces response times by 5%, 10% or 20%. Operating command accuracy is sampled separately per response using provisional rank ranges of 44–64%, 66–86% and 85–99% of the requested setting, within role-specific operating limits. The AuxOp maintains a cooling reserve, which prevented the occasional heat trips seen during initial tuning while retaining delayed maintenance. This is gameplay balancing using fictional model units.

The observed delivery benchmarks are within two percentage points of the requested 50%, 70% and 85%. Manager coordination slightly improves delivery and makes crew responses visibly faster. The timing ranges need no adjustment from these scripted results. Human playtesting is still needed to evaluate how the delays feel. Reproduce the comparison with `tests/autonomy_balance.gd`.
