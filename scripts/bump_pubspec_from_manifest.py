#!/usr/bin/env python3
"""
Reads remote app.json, bumps semver patch (+1) and version_code (+1), writes pubspec.yaml.

Usage:
  python3 scripts/bump_pubspec_from_manifest.py [--manifest URL] [--pubspec PATH]

Env:
  MANIFEST_URL — default manifest URL if --manifest omitted.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import urllib.error
import urllib.request


VERSION_LINE_RE = re.compile(
    r"^(version:\s*)([^\s#]+)(\s*)$", re.MULTILINE
)


def parse_semver_core(version: str) -> tuple[int, int, int]:
    core = version.strip().split("+", 1)[0].strip()
    parts = core.split(".")
    if len(parts) < 3:
        raise ValueError(f"expected x.y.z, got: {version!r}")
    return int(parts[0]), int(parts[1]), int(parts[2])


def bump_patch(version: str) -> str:
    major, minor, patch = parse_semver_core(version)
    return f"{major}.{minor}.{patch + 1}"


def read_pubspec_version(pubspec_path: str) -> tuple[str, int]:
    with open(pubspec_path, encoding="utf-8") as f:
        text = f.read()
    m = VERSION_LINE_RE.search(text)
    if not m:
        raise RuntimeError("no version: line in pubspec.yaml")
    full = m.group(2).strip()
    if "+" in full:
        name, build = full.split("+", 1)
        return name.strip(), int(build.strip())
    return full.strip(), 0


def write_pubspec_version(pubspec_path: str, version_name: str, build: int) -> None:
    with open(pubspec_path, encoding="utf-8") as f:
        text = f.read()

    def repl(mm: re.Match[str]) -> str:
        return f"{mm.group(1)}{version_name}+{build}{mm.group(3)}"

    new_text, n = VERSION_LINE_RE.subn(repl, text, count=1)
    if n != 1:
        raise RuntimeError("failed to replace version in pubspec.yaml")
    with open(pubspec_path, "w", encoding="utf-8") as f:
        f.write(new_text)


def fetch_manifest(url: str) -> dict:
    req = urllib.request.Request(url, headers={"User-Agent": "vocechat-build/1"})
    with urllib.request.urlopen(req, timeout=60) as resp:
        return json.load(resp)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--manifest",
        default=None,
        help="URL of app.json (or MANIFEST_URL env)",
    )
    parser.add_argument(
        "--pubspec",
        default="pubspec.yaml",
        help="Path to pubspec.yaml",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print values only, do not write pubspec",
    )
    args = parser.parse_args()

    url = args.manifest or os.environ.get("MANIFEST_URL")
    if not url:
        print("error: pass --manifest or set MANIFEST_URL", file=sys.stderr)
        return 2

    allow_missing = os.environ.get("ALLOW_MISSING_MANIFEST", "").lower() in (
        "1",
        "true",
        "yes",
    )

    remote_ver = None
    remote_code = None
    try:
        data = fetch_manifest(url)
        remote_ver = data.get("version")
        if remote_ver is not None:
            remote_ver = str(remote_ver).strip()
        raw_code = data.get("version_code")
        if raw_code is None:
            raw_code = data.get("versionCode")
        if raw_code is not None:
            remote_code = int(raw_code)
    except (urllib.error.URLError, urllib.error.HTTPError, TimeoutError, json.JSONDecodeError, ValueError) as e:
        if not allow_missing:
            print(f"error: cannot fetch or parse manifest {url!r}: {e}", file=sys.stderr)
            return 1
        print(f"warning: manifest unavailable ({e}), using local pubspec bump", file=sys.stderr)
        data = None

    pubspec_path = args.pubspec

    if data is not None and remote_ver:
        new_name = bump_patch(remote_ver)
        if remote_code is not None:
            new_build = remote_code + 1
        else:
            _, local_build = read_pubspec_version(pubspec_path)
            new_build = local_build + 1
    else:
        local_name, local_build = read_pubspec_version(pubspec_path)
        new_name = bump_patch(local_name)
        new_build = local_build + 1

    print(f"NEW_VERSION_NAME={new_name}")
    print(f"NEW_BUILD_NUMBER={new_build}")

    if args.dry_run:
        return 0

    write_pubspec_version(pubspec_path, new_name, new_build)
    return 0


if __name__ == "__main__":
    sys.exit(main())
