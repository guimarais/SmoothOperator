## Design

Gate the first job of the existing main-push release workflow on the repository variable `ENABLE_NATIVE_RELEASES` being exactly `true`. GitHub treats an unset variable as an empty string, so the default pauses the entire dependent job graph, including tag allocation, builds and release publication. Set the variable to `true` to resume for future main pushes. Manually triggered development builds and PR tests are unchanged. The browser Pages workflow remains independent.

A skipped merge is not queued for a later native release: re-enabling applies to a future main push associated with a merged PR. Existing release safety and versioning checks remain in place when enabled.
