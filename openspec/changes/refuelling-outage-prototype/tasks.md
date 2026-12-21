## Prototype

- [x] Record the agreed prototype scope and provisional outage rules.
- [x] Build a standalone refuelling prototype comparing 3×3 and 4×4 sliding puzzles with fresh-fuel choices and visible costs.
- [x] Add a three-versus-five usage level comparison using the same board.
- [x] Replace the sliding puzzle with a three-level 3×3/4×4/5×5 vessel prototype, direct swaps, fuel aging, storage and emergency loans.
- [x] Replace striped bundle tiles with muted assembly-head styling and C1/C2/C3 usage outlines.
- [x] Cap Burnup Bonus at 5% while retaining the empty-position penalty.
- [ ] Playtest the approaches on phone and desktop and record the verdict.
- [x] Record the accepted prototype direction for capture on the throwaway `feature/refuelling-outage-prototype` branch. User accepted the design on 2026-12-21; physical-device playtesting remains pending.
- [ ] Implement the validated design in a separately scoped production change.

## Verification

- The previous three-bundle prototype was replaced by the sliding puzzle; fresh verification is recorded below.
- Both board sizes passed model checks for legal moves, scoring, extra fuel, discounts, training and credit. Both scripts parsed, strict OpenSpec validation passed, and `git diff --check` passed.
- Usage-level comparison: scripts parsed; both board sizes and level counts passed checks for legal moves, target counts, fresh-fuel counts and bonus bounds. Strict OpenSpec validation and `git diff --check` passed. Human comparison remains pending.
- Vessel prototype: scripts parsed and model checks passed for all three sizes, swaps, installation, retirement, output limits, emergency loans, repayment and insolvency. Strict OpenSpec validation and `git diff --check` passed. Player-facing visual and physical-device interaction checks remain pending.
- The in-app browser blocked local-file previews. Visual inspection, physical-device playtesting and the puzzle verdict remain pending.
