## MODIFIED Requirements

### Requirement: Automatically version and publish native releases
Automatic native release builds and publication SHALL remain paused unless the `ENABLE_NATIVE_RELEASES` repository variable is set to `true`. When enabled, a merged pull request to main SHALL trigger a repeatable, tested release build of all four native platforms and publish a new versioned GitHub Release. Release versions SHALL start at `0.1` and advance by exactly `0.01` for each successful new release.

#### Scenario: Release builds are paused
- **GIVEN** `ENABLE_NATIVE_RELEASES` is unset or is not `true`
- **WHEN** a pull request merges into main
- **THEN** no native release version is allocated, no native release builds run, and no GitHub Release is published
- **AND** browser deployment remains independent

#### Scenario: Resume native releases
- **GIVEN** `ENABLE_NATIVE_RELEASES` is `true` and the required signing credentials are configured
- **WHEN** a pull request merges into main and the release tests and platform exports succeed
- **THEN** GitHub Actions publishes the next versioned release and all required native artifacts
- **AND** merges skipped while paused are not automatically built retroactively

#### Scenario: Prevent an incomplete release
- **GIVEN** native releases are enabled
- **WHEN** a test or build fails or a required signing credential is missing
- **THEN** the workflow fails without publishing a partial release or consuming a new version

#### Scenario: Rebuild a released commit
- **GIVEN** native releases are enabled and a main merge commit already has its release version tag
- **WHEN** its release workflow is retried
- **THEN** the workflow reuses that version instead of allocating a new one

#### Scenario: Ignore a direct main push
- **WHEN** a main push is not associated with a merged pull request
- **THEN** it does not allocate or publish a release version
