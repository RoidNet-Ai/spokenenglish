#!/usr/bin/env python3
"""Fails when a store description is shorter than the fleet floor.

The rule: Google Play 2500-3900 characters, Apple 1800-3500, per launch
language, and a description only ever grows. This is the check that keeps a
"small fix" from quietly cutting a page in half.
"""
import sys

FILES = {
    "docs/store/play-en.txt": (2500, 3900),
    "docs/store/play-ar.txt": (2500, 3900),
    "docs/store/apple-en.txt": (1800, 3500),
    "docs/store/apple-ar.txt": (1800, 3500),
}


def main() -> int:
    bad = []
    for path, (low, high) in FILES.items():
        try:
            text = open(path, encoding="utf-8").read()
        except FileNotFoundError:
            bad.append(f"{path}: missing")
            continue
        n = len(text)
        state = "ok" if low <= n <= high else "FAIL"
        print(f"{path}: {n} characters ({low}-{high}) {state}")
        if not low <= n <= high:
            bad.append(f"{path}: {n} characters, outside {low}-{high}")
    if bad:
        for line in bad:
            print(f"::error::{line}")
        return 1
    print("store copy: every description is inside its floor")
    return 0


if __name__ == "__main__":
    sys.exit(main())
