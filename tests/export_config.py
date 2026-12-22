"""Verify release version allocation and export metadata in a temporary project."""

import configparser
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import textwrap

root = Path(__file__).resolve().parents[1]
script = root / ".github/scripts/configure-export.py"
sys.path.insert(0, str(script.parent))
from release_version import next_tag, version_number

assert next_tag([]) == "v0.1"
assert next_tag(["v0.1"]) == "v0.11"
assert next_tag(["v0.14", "v0.11", "v0.1", "unrelated"]) == "v0.15"
assert next_tag(["v0.99"]) == "v1.00"
assert next_tag(["v1.00"]) == "v1.01"
assert version_number("v0.1") == 10
assert version_number("v0.11") == 11

source = (root / "desktop/export_presets.cfg").read_text()
project_source = (root / "desktop/project.godot").read_text()
assert 'config/version="0.1"' in project_source

with tempfile.TemporaryDirectory() as working:
    presets = Path(working) / "desktop/export_presets.cfg"
    presets.parent.mkdir()
    presets.write_text(source)
    project = presets.parent / "project.godot"
    project.write_text(project_source)

    def run(*arguments, check=True):
        return subprocess.run([sys.executable, str(script), *arguments], cwd=working, check=check, capture_output=True)

    def options(name):
        config = configparser.ConfigParser(interpolation=None)
        config.read(presets)
        section = next(section for section in config.sections() if config[section].get("name") == f'"{name}"')
        return config[f"{section}.options"]

    assert run("--version", "v0.2.0", check=False).returncode != 0
    assert presets.read_text() == source
    assert project.read_text() == project_source

    run("--version", "v0.1", "--ios-team", "0000000000")
    ios = options("iOS")
    assert ios["application/app_store_team_id"] == '"0000000000"'
    assert ios["application/export_project_only"] == "true"
    assert ios["application/short_version"] == '"0.1.0"'
    assert options("Android")["version/code"] == "10"

    profile = "47A34F97-0892-452E-81A3-A15F08ADE308"
    run("--version", "v0.11", "--ios-team", "ABCDE12345", "--ios-profile", profile)
    for name in ("Android", "Android Play Store"):
        android = options(name)
        assert android["version/code"] == "11"
        assert android["version/name"] == '"0.11"'
    ios = options("iOS")
    assert ios["application/short_version"] == '"0.11.0"'
    assert ios["application/version"] == '"11"'
    assert ios["application/provisioning_profile_specifier_release"] == f'"{profile}"'
    assert ios["application/export_project_only"] == "false"
    assert 'config/version="0.11"' in project.read_text()

workflow = (root / ".github/workflows/development.yml").read_text()
step = re.search(
    r"- name: Configure Android SDK\n\s+run: \|\n(?P<script>.*?)(?=\n\s+- name: Build Android debug APK)",
    workflow,
    re.S,
)
assert step, "Android SDK configuration step not found"
with tempfile.TemporaryDirectory() as working:
    sdk = Path(working) / "android sdk"
    sdkmanager = sdk / "cmdline-tools/latest/bin/sdkmanager"
    sdkmanager.parent.mkdir(parents=True)
    sdkmanager.write_text('#!/bin/sh\nprintf "%s\\n" "$@" > "$ANDROID_HOME/invoked.txt"\n')
    sdkmanager.chmod(0o755)
    env = os.environ.copy()
    env.update(ANDROID_HOME=str(sdk), JAVA_HOME=working, XDG_CONFIG_HOME=str(Path(working) / "config"), PATH=os.defpath)
    configured = subprocess.run(["bash", "-e", "-o", "pipefail", "-c", textwrap.dedent(step.group("script"))], env=env, text=True, capture_output=True)
    assert configured.returncode == 0, configured.stderr
    assert (sdk / "invoked.txt").read_text().splitlines() == ["--install", "platform-tools", "platforms;android-35", "build-tools;35.0.0"]
    settings = Path(env["XDG_CONFIG_HOME"]) / "godot/editor_settings-4.5.tres"
    assert f'export/android/android_sdk_path = "{sdk}"' in settings.read_text()

print("Development and release version allocation, export metadata and Android SDK setup checks passed")
