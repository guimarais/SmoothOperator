## Context
A hosted manual development run failed in the Android SDK configuration step with `sdkmanager: command not found`. GitHub's runner image places the command-line tools under `$ANDROID_HOME/cmdline-tools/latest/bin`, which need not be in PATH.

## Decision
Invoke `sdkmanager` by its path under `ANDROID_HOME`, the same SDK root already supplied to Godot and used by later validation. Exercise the workflow's actual setup script with an SDK fixture whose command-line tools directory is not on PATH. Preserve the existing SDK package versions and signing behavior.
