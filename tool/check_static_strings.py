#!/usr/bin/env python3
"""Checks Flutter screens/widgets for hardcoded static UI strings and ARB sync.

Usage:
  python3 tool/check_static_strings.py
  python3 tool/check_static_strings.py --file lib/features/loans/presentation/screens/add_loan_screen.dart
  python3 tool/check_static_strings.py --include-app-strings
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
L10N_DIR = ROOT / "lib" / "l10n"
SCAN_ROOTS = [
    ROOT / "lib" / "features",
    ROOT / "lib" / "shared",
]

# Matches UI widget/property calls with string literals.
UI_STRING_PATTERNS = [
    ("Text", re.compile(r"""\bText\(\s*(['"])((?:\\.|(?!\1).)+)\1""")),
    (
        "UIProperty",
        re.compile(
            r"""\b(?:labelText|hintText|helperText|errorText|tooltip|semanticLabel|title|subtitle)\s*:\s*(['"])((?:\\.|(?!\1).)+)\1"""
        ),
    ),
]

APP_STRINGS_PATTERN = re.compile(r"\bAppStrings\.[A-Za-z0-9_]+\b")
HAS_LETTERS = re.compile(r"[A-Za-z]{2,}")
ONLY_INTERPOLATION = re.compile(r"^\$\{?[^}]+\}?$")

QUALITY_PATTERNS = [
    ("BuildHelperMethod", re.compile(r"^\s*Widget\s+_build[A-Z][A-Za-z0-9_]*\s*\(")),
    ("HardcodedColor", re.compile(r"\bColors\.(?!transparent\b)[A-Za-z0-9_]+|\bColor\(0x[0-9A-Fa-f]+\)")),
    ("ImperativeNav", re.compile(r"\bNavigator\.(?:of\([^)]+\)\.)?push|\bMaterialPageRoute\b")),
    ("PrintCall", re.compile(r"\bprint\(")),
]


def is_ignorable_literal(value: str) -> bool:
    stripped = value.strip()
    if not stripped:
        return True
    if ONLY_INTERPOLATION.match(stripped):
        return True
    # Remove Dart string interpolations before checking if any hardcoded words remain.
    without_interp = re.sub(r"\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_]*", "", stripped)
    return not HAS_LETTERS.search(without_interp)


def iter_dart_files(single_file: str | None) -> list[Path]:
    if single_file:
        target = (ROOT / single_file).resolve() if not Path(single_file).is_absolute() else Path(single_file)
        return [target] if target.exists() else []

    files: list[Path] = []
    for base in SCAN_ROOTS:
        if not base.exists():
            continue
        for path in sorted(base.rglob("*.dart")):
            rel = path.relative_to(ROOT).as_posix()
            if rel.endswith((".g.dart", ".freezed.dart")):
                continue
            if base.name == "features" and "/presentation/" not in rel:
                continue
            files.append(path)
    return files


def check_arb_files() -> list[str]:
    issues: list[str] = []
    en_path = L10N_DIR / "app_en.arb"
    if not en_path.exists():
        return [f"Missing base ARB file: {en_path.relative_to(ROOT)}"]

    en_data = json.loads(en_path.read_text(encoding="utf-8"))
    en_keys = {k for k in en_data if not k.startswith("@")}

    for locale_name in ("app_gu.arb", "app_hi.arb"):
        locale_path = L10N_DIR / locale_name
        if not locale_path.exists():
            issues.append(f"Missing locale ARB file: {locale_path.relative_to(ROOT)}")
            continue
        loc_data = json.loads(locale_path.read_text(encoding="utf-8"))
        loc_keys = {k for k in loc_data if not k.startswith("@")}
        missing = sorted(en_keys - loc_keys)
        if missing:
            issues.append(
                f"{locale_path.relative_to(ROOT)} is missing {len(missing)} key(s) from app_en.arb: "
                + ", ".join(missing[:10])
                + (" ..." if len(missing) > 10 else "")
            )
    return issues


def scan_file(
    path: Path, include_app_strings: bool, check_quality: bool
) -> list[tuple[int, str, str]]:
    findings: list[tuple[int, str, str]] = []
    raw_lines = path.read_text(encoding="utf-8").splitlines()
    # Mask comment/import lines with blanks so line numbers stay exact for multi-line matches.
    sanitized_lines = [
        "" if (ln.strip().startswith("//") or ln.strip().startswith("import ")) else ln
        for ln in raw_lines
    ]
    full_text = "\n".join(sanitized_lines)

    for label, pattern in UI_STRING_PATTERNS:
        for match in pattern.finditer(full_text):
            literal = match.group(2)
            if not is_ignorable_literal(literal):
                line_no = full_text.count("\n", 0, match.start()) + 1
                findings.append((line_no, label, literal))

    for idx, line in enumerate(sanitized_lines, start=1):
        if not line:
            continue
        if include_app_strings:
            for match in APP_STRINGS_PATTERN.finditer(line):
                findings.append((idx, "AppStrings", match.group(0)))

        if check_quality:
            for label, pattern in QUALITY_PATTERNS:
                for match in pattern.finditer(line):
                    findings.append((idx, label, match.group(0).strip()))

    findings.sort(key=lambda item: (item[0], item[1]))
    return findings


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Check Flutter presentation files for static UI strings, ARB sync, and code quality."
    )
    parser.add_argument(
        "--file",
        help="Check a single Dart file instead of all presentation/shared files.",
    )
    parser.add_argument(
        "--include-app-strings",
        action="store_true",
        help="Also flag AppStrings.* usages that are not backed by ARB l10n.",
    )
    parser.add_argument(
        "--quality",
        action="store_true",
        help="Also flag Widget _build* helper methods, hardcoded Colors, imperative Navigator.push, and print().",
    )
    args = parser.parse_args()

    arb_issues = check_arb_files()
    files = iter_dart_files(args.file)
    total_findings = 0
    files_with_issues = 0

    for path in files:
        findings = scan_file(
            path,
            include_app_strings=args.include_app_strings,
            check_quality=args.quality,
        )
        if not findings:
            continue
        files_with_issues += 1
        rel = path.relative_to(ROOT).as_posix()
        for line_no, kind, snippet in findings:
            total_findings += 1
            print(f"{rel}:{line_no}: [{kind}] {snippet!r}")

    for issue in arb_issues:
        print(f"ARB: {issue}")

    print(
        f"\nChecked {len(files)} file(s): {total_findings} issue(s) in {files_with_issues} file(s), "
        f"{len(arb_issues)} ARB sync issue(s)."
    )
    return 1 if (total_findings > 0 or arb_issues) else 0


if __name__ == "__main__":
    sys.exit(main())
