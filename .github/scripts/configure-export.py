"""Configure version and Apple signing metadata in the CI checkout."""

import argparse
import configparser
from pathlib import Path
import re

parser = argparse.ArgumentParser()
parser.add_argument("--release", nargs=2, metavar=("TAG", "BUILD_NUMBER"))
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


if args.release:
    tag, build_number = args.release
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", tag):
        parser.error("Release tag must be vMAJOR.MINOR.PATCH")
    if not build_number.isdecimal() or not 1 <= int(build_number) <= 2100000000:
        parser.error("Invalid mobile build number")
    version = tag[1:]
    for name in ("Android", "Android Play Store"):
        options(name)["version/code"] = build_number
        options(name)["version/name"] = f'"{version}"'
    options("iOS")["application/short_version"] = f'"{version}"'
    options("iOS")["application/version"] = f'"{build_number}"'

if args.ios_team is not None:
    if not re.fullmatch(r"[A-Z0-9]{10}", args.ios_team):
        parser.error("Apple Team ID must contain ten uppercase letters or digits")
    options("iOS")["application/app_store_team_id"] = f'"{args.ios_team}"'

if args.ios_profile is not None:
    if not args.release or not args.ios_team or not re.fullmatch(r"[0-9A-Fa-f-]{36}", args.ios_profile):
        parser.error("Signed iOS export requires a release version, team ID and provisioning profile UUID")
    options("iOS")["application/provisioning_profile_specifier_release"] = f'"{args.ios_profile}"'
    options("iOS")["application/export_project_only"] = "false"

with path.open("w") as output:
    config.write(output, space_around_delimiters=False)
