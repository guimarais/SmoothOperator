"""Configure version and Apple signing metadata in the CI checkout."""

import argparse
import configparser
from pathlib import Path
import re

from release_version import version_number

parser = argparse.ArgumentParser()
parser.add_argument("--version", metavar="TAG")
parser.add_argument("--ios-team")
parser.add_argument("--ios-profile")
args = parser.parse_args()

path = Path("desktop/export_presets.cfg")
config = configparser.ConfigParser(interpolation=None)
config.optionxform = str
if not config.read(path):
    parser.error(f"Missing export presets: {path}")


def options(name):
    section = next(section for section in config.sections() if config[section].get("name") == f'"{name}"')
    return config[f"{section}.options"]


if args.version:
    try:
        build_number = version_number(args.version)
    except ValueError as error:
        parser.error(str(error))
    if not 10 <= build_number <= 2100000000:
        parser.error("Invalid mobile build number")
    version = args.version[1:]
    major, minor = version.split(".")
    for name in ("Android", "Android Play Store"):
        options(name)["version/code"] = str(build_number)
        options(name)["version/name"] = f'"{version}"'
    options("iOS")["application/short_version"] = f'"{int(major)}.{int(minor)}.0"'
    options("iOS")["application/version"] = f'"{build_number}"'

if args.ios_team is not None:
    if not re.fullmatch(r"[A-Z0-9]{10}", args.ios_team):
        parser.error("Apple Team ID must contain ten uppercase letters or digits")
    options("iOS")["application/app_store_team_id"] = f'"{args.ios_team}"'

if args.ios_profile is not None:
    if not args.version or not args.ios_team or not re.fullmatch(r"[0-9A-Fa-f-]{36}", args.ios_profile):
        parser.error("Signed iOS export requires a release version, team ID and provisioning profile UUID")
    options("iOS")["application/provisioning_profile_specifier_release"] = f'"{args.ios_profile}"'
    options("iOS")["application/export_project_only"] = "false"

with path.open("w") as output:
    config.write(output, space_around_delimiters=False)

if args.version:
    project = Path("desktop/project.godot")
    content = project.read_text()
    content = re.sub(r'^config/version=.*$', f'config/version="{version}"', content, flags=re.MULTILINE)
    project.write_text(content)
