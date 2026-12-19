## 1. Pause native releases

- [x] 1.1 Gate automatic native releases on an opt-in repository variable, leaving PR tests and manual development builds intact.
- [x] 1.2 Update the release and mobile build documentation with the pause and resumption policy.

## 2. Verification and delivery

- [x] 2.1 Verify the gate and dependent jobs, validate the OpenSpec change and check the diff.
- [ ] 2.2 Open a PR targeting development and verify its hosted checks.

## Verification

- Verified the release prepare job is gated on `ENABLE_NATIVE_RELEASES == 'true'`, with build and publication depending on it; the variable is absent in the repository. Manual development routing remains unchanged.
- `openspec validate pause-native-releases --strict`, `git diff --check`, export metadata tests, and actionlint passed. The existing unsupported `concurrency.queue` diagnostic was excluded from actionlint, as in the mobile-builds verification.
- Hosted checks and verification of the paused release after integration remain pending.
