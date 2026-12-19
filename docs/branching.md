# Branching and delivery

Smooth Operator uses two permanent branches and short-lived branches for individual changes.

| Branch | Purpose | Base | Merge target |
| --- | --- | --- | --- |
| `main` | Stable releases. GitHub Pages publishes this branch. | — | — |
| `development` | Integration and testing of upcoming releases | `main` initially | `main` at release |
| `feature/<change-id>` | New functionality | `development` | `development` |
| `fix/<change-id>` | Bug fix for development | `development` | `development` |
| `hotfix/<change-id>` | Urgent fix for a published release | `main` | `main`, then sync into `development` |

For documentation-only or maintenance changes, use `docs/<change-id>` or `chore/<change-id>` from `development`.

## Start a change

1. Check the current branch and working tree. Preserve existing work. Update the local base from its upstream before starting an independent change.
2. Choose a kebab-case OpenSpec change ID and create its branch from `development`. Use the same ID in the branch name and OpenSpec change directory. A large existing OpenSpec change may span several branches, each named for the milestone, for example `feature/pixel-art-career-fleet-management`.
3. Create or update the OpenSpec proposal, design, requirements and task list for the branch scope. Link any parent change and record the scoped tasks. For a small fix that preserves specified behavior, use the relevant existing spec and record the regression case with the change.
4. Implement only that scope. Commit logically related code, specs, tests and assets together in small commits. Keep generated Godot builds out of Git.

## Integrate into development

1. Run `git diff --check`, OpenSpec strict validation for the change, and the relevant Godot or browser tests. For desktop UI or art changes, run the game and inspect the affected view.
2. Update the task list with completed checks. Leave genuinely unfinished parent milestone tasks pending.
3. Push the branch and open a PR targeting `development`. Include the change ID, summary, verification and screenshots for visual changes.
4. Merge the reviewed feature or fix PR using squash merge, then remove the completed short-lived branch when appropriate. Keep `development` ready for playtesting.
5. Archive an OpenSpec change when its entire scope has been implemented and verified. For a shared change spanning milestones, leave it active until all required tasks are complete. Archive through the final feature PR or a dedicated finalization PR.

## Release

1. Test `development` as a whole. Confirm the HTML edition remains accessible and review the automatically generated native builds for supported platforms.
2. Open a release PR from `development` to `main`. The PR checks run the tests and build all four native platforms using the next proposed version. Use a merge commit to preserve shared ancestry across releases.
3. After the approved PR merges into `main`, the release workflow tests and exports all four native platforms, creates the next version tag and attaches the binaries to a GitHub Release. The first release is `v0.1`, then versions increase by 0.01 (`v0.11`, `v0.12`, and so on). Configure mobile signing credentials before merging. Verify GitHub Pages and all release artifacts. See [mobile builds](mobile-builds.md) for workflow details.
4. Keep release and production fixes synchronized back into `development`.

A hotfix follows its own OpenSpec scope and the same verification process, with `main` as the base and first merge target. After merging, merge `main` back into `development` through a synchronization PR.

Branch conventions apply to changes started after this policy is adopted. The existing pixel-art-career change remains the parent roadmap while future implementation milestones receive their own branches and PRs.
