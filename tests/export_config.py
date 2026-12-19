"""Verify CI export metadata without changing the project's tracked presets."""

import configparser
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
script = root / ".github/scripts/configure-export.py"
source = (root / "desktop/export_presets.cfg").read_text()

with tempfile.TemporaryDirectory() as working:
    presets = Path(working) / "desktop/export_presets.cfg"
    presets.parent.mkdir()
    presets.write_text(source)

    def run(*arguments, check=True):
        return subprocess.run([sys.executable, str(script), *arguments], cwd=working, check=check, capture_output=True)

    def options(name):
        config = configparser.ConfigParser(interpolation=None)
        config.read(presets)
        section = next(section for section in config.sections() if config[section].get("name") == f'"{name}"')
        return config[f"{section}.options"]

    assert run("--release", "v0.2", "17", check=False).returncode != 0
    assert presets.read_text() == source

    run("--ios-team", "0000000000")
    ios = options("iOS")
    assert ios["application/app_store_team_id"] == '"0000000000"'
    assert ios["application/export_project_only"] == "true"

    profile = "47A34F97-0892-452E-81A3-A15F08ADE308"
    run("--release", "v0.2.0", "17", "--ios-team", "ABCDE12345", "--ios-profile", profile)
    for name in ("Android", "Android Play Store"):
        android = options(name)
        assert android["version/code"] == "17"
        assert android["version/name"] == '"0.2.0"'
    ios = options("iOS")
    assert ios["application/short_version"] == '"0.2.0"'
    assert ios["application/version"] == '"17"'
    assert ios["application/provisioning_profile_specifier_release"] == f'"{profile}"'
    assert ios["application/export_project_only"] == "false"

print("Development and tagged release export metadata checks passed")
