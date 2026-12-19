"""Allocate release versions in exact hundredths, using existing Git tags."""

import argparse
import re
import subprocess


def version_number(tag):
    match = re.fullmatch(r"v(0|[1-9][0-9]*)\.([0-9]{1,2})", tag)
    if not match:
        raise ValueError("Version tag must be vMAJOR.MINOR with one or two decimal places")
    major, minor = match.groups()
    return int(major) * 100 + int(minor.ljust(2, "0"))


def format_tag(number):
    if number == 10:
        return "v0.1"
    return f"v{number // 100}.{number % 100:02d}"


def release_tags(tags):
    result = []
    for tag in tags:
        try:
            number = version_number(tag)
        except ValueError:
            continue
        if number >= 10:
            result.append((number, tag))
    return result


def next_tag(tags):
    return format_tag(max((number for number, _ in release_tags(tags)), default=9) + 1)


def git(*args):
    return subprocess.check_output(["git", *args], text=True).splitlines()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--reuse-current", action="store_true", help="Reuse an existing release tag on this commit when retrying")
    args = parser.parse_args()
    tags = git("tag", "--list")
    if args.reuse_current:
        current = release_tags(git("tag", "--points-at", "HEAD"))
        if current:
            print(max(current)[1])
            raise SystemExit(0)
        previous = release_tags(tags)
        if previous:
            latest = max(previous)[1]
            if subprocess.run(["git", "merge-base", "--is-ancestor", "HEAD", latest], check=False).returncode == 0:
                parser.error("This commit is older than the latest released version")
    print(next_tag(tags))
