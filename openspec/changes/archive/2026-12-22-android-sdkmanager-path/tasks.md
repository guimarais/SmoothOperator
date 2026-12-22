## Implementation
- [x] Exercise the Android SDK workflow setup with the SDK manager absent from PATH.
- [x] Invoke the SDK manager through the Android SDK root.
- [x] Run regression checks, strict OpenSpec validation and `git diff --check`.
- [x] Run and inspect the hosted Android development build.

## Verification
- The hosted manual run [51085159137](https://github.com/guimarais/SmoothOperator/actions/runs/51085159137) failed at SDK setup with `sdkmanager: command not found` (exit 127).
- A regression in `tests/export_config.py` executes the actual workflow setup with a fake SDK root containing spaces and without SDK tools on PATH. It failed with exit 127 before the fix and passed afterward, checking the SDK arguments and Godot settings.
- `python3 tests/export_config.py`, strict OpenSpec validation and `git diff --check` passed.
- Hosted [Android run 51086277339](https://github.com/guimarais/SmoothOperator/actions/runs/51086277339) passed at commit `bdae565`: SDK setup succeeded, the debug APK passed signature and alignment checks, and the Android artifact was uploaded.
