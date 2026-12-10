#!/usr/bin/env python3
"""Bump pubspec.yaml version, build release APK/AAB, and output a named artifact.

Usage:
  python3 tool/build_release.py
  python3 tool/build_release.py --target appbundle
  python3 tool/build_release.py --bump patch
  python3 tool/build_release.py --dry-run
"""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PUBSPEC_PATH = ROOT / "pubspec.yaml"

NAME_RE = re.compile(r"^name:\s*([A-Za-z0-9_]+)\s*$", re.MULTILINE)
VERSION_RE = re.compile(
    r"^version:\s*(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?\s*$", re.MULTILINE
)


def parse_pubspec(text: str) -> tuple[str, int, int, int, int]:
    name_match = NAME_RE.search(text)
    app_name = name_match.group(1) if name_match else "app"

    ver_match = VERSION_RE.search(text)
    if not ver_match:
        raise ValueError("Could not find 'version: X.Y.Z+N' in pubspec.yaml.")

    major = int(ver_match.group(1))
    minor = int(ver_match.group(2))
    patch = int(ver_match.group(3))
    build = int(ver_match.group(4) or "0")
    return app_name, major, minor, patch, build


def compute_next_version(
    major: int, minor: int, patch: int, build: int, bump: str
) -> tuple[str, int]:
    if bump == "none":
        return f"{major}.{minor}.{patch}", build
    next_build = build + 1
    if bump == "major":
        return f"{major + 1}.0.0", next_build
    if bump == "minor":
        return f"{major}.{minor + 1}.0", next_build
    if bump == "patch":
        return f"{major}.{minor}.{patch + 1}", next_build
    return f"{major}.{minor}.{patch}", next_build


def resolve_flutter_cmd() -> list[str]:
    if shutil.which("fvm"):
        return ["fvm", "flutter"]
    if shutil.which("flutter"):
        return ["flutter"]
    raise RuntimeError("Neither 'fvm' nor 'flutter' was found on PATH.")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Bump pubspec.yaml version and build a named release APK/AAB."
    )
    parser.add_argument(
        "--target",
        choices=("apk", "appbundle"),
        default="apk",
        help="Build target (default: apk).",
    )
    parser.add_argument(
        "--bump",
        choices=("build", "patch", "minor", "major", "none"),
        default="build",
        help="Version component to bump before building (default: build).",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print the version bump and build command without modifying files or building.",
    )
    args = parser.parse_args()

    pubspec_text = PUBSPEC_PATH.read_text(encoding="utf-8")
    app_name, major, minor, patch, build = parse_pubspec(pubspec_text)
    old_ver = f"{major}.{minor}.{patch}+{build}"
    build_name, build_number = compute_next_version(
        major, minor, patch, build, args.bump
    )
    new_ver = f"{build_name}+{build_number}"

    flutter_cmd = resolve_flutter_cmd()
    cmd = [
        *flutter_cmd,
        "build",
        args.target,
        "--release",
        f"--build-name={build_name}",
        f"--build-number={build_number}",
    ]

    if args.target == "apk":
        raw_out = ROOT / "build" / "app" / "outputs" / "flutter-apk" / "app-release.apk"
        named_out = (
            ROOT
            / "build"
            / "app"
            / "outputs"
            / "flutter-apk"
            / f"{app_name}_v{build_name}_build{build_number}.apk"
        )
    else:
        raw_out = (
            ROOT / "build" / "app" / "outputs" / "bundle" / "release" / "app-release.aab"
        )
        named_out = (
            ROOT
            / "build"
            / "app"
            / "outputs"
            / "bundle"
            / "release"
            / f"{app_name}_v{build_name}_build{build_number}.aab"
        )

    print(f"App:     {app_name}")
    print(f"Version: {old_ver} -> {new_ver}")
    print(f"Command: {' '.join(cmd)}")
    print(f"Output:  {named_out.relative_to(ROOT)}")

    if args.dry_run:
        return 0

    updated_pubspec = VERSION_RE.sub(f"version: {new_ver}", pubspec_text, count=1)
    PUBSPEC_PATH.write_text(updated_pubspec, encoding="utf-8")

    result = subprocess.run(cmd, cwd=ROOT)
    if result.returncode != 0:
        print("Build failed. Reverting pubspec.yaml version...", file=sys.stderr)
        PUBSPEC_PATH.write_text(pubspec_text, encoding="utf-8")
        return result.returncode

    if not raw_out.exists():
        print(f"Expected build output not found at {raw_out}", file=sys.stderr)
        return 1

    shutil.copy2(raw_out, named_out)
    print(f"\nRelease build ready: {named_out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
