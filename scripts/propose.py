#!/usr/bin/env python3
"""Move each of a pipeline's packages to upstream's latest release, one at a time.

The propose half of every bump: for each package it runs that package's bump
script on its own, so a feed that cannot be read marks that package broken and
nothing else. Packages that moved go forward to be tested; broken ones are
reported; the rest are already at upstream's latest. The `formula` kind covers
the third-party formulae, whose bump also builds the bottle the caller
publishes.

A package whose candidate would be byte for byte the one that already failed
and was reported (same upstream version, same package file, same workflows and
scripts) is not tested again: it goes in `known` instead of `moved`, and its
issue stays open without the run turning red. Testing it again could only
repeat the same email every day, which is how a real alert stops being read.
It is tested again as soon as anything in it changes, a week after the last
red run as a reminder, or on any run started by hand (RETEST_ALL=true).

Writes `moved`, `broken`, `known`, `fingerprints` and `message` to
$GITHUB_OUTPUT when it is set, and prints them either way. `fingerprints` is
`<token>=<hash> ...` for every package that moved or broke, which finish.py
records in its issue. `message` is `<token> <version>, ...`, the tap's commit
subject style.

Usage:
    scripts/propose.py github orca-linux
    scripts/propose.py proton proton-authenticator-linux proton-mail-linux proton-meet-linux proton-pass-linux
    scripts/propose.py electron mistral-vibe-app-linux
    scripts/propose.py formula crw proton-drive-cli
"""

from __future__ import annotations

import datetime
import hashlib
import importlib.util
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPTS = ROOT / "scripts"

spec = importlib.util.spec_from_file_location("report_ci", SCRIPTS / "report-ci.py")
report_ci = importlib.util.module_from_spec(spec)
spec.loader.exec_module(report_ci)

# kind -> how to bump one package. Each script exits non-zero when it cannot read
# upstream or cannot rewrite its package, and leaves the files untouched then.
KINDS = {
    "github": lambda token: [SCRIPTS / "bump-cask.py", ROOT / "Casks" / f"{token}.rb"],
    "claude": lambda token: [SCRIPTS / "bump-claude.py", ROOT / "Casks" / f"{token}.rb"],
    "proton": lambda token: [SCRIPTS / "bump-proton.py", ROOT / "Casks" / f"{token}.rb"],
    "electron": lambda token: [SCRIPTS / "bump-electron.py", ROOT / "Casks" / f"{token}.rb"],
    "formula": lambda token: [SCRIPTS / "bump-formula.py", token],
}


def path(token: str) -> str:
    return f"Casks/{token}.rb" if (ROOT / "Casks" / f"{token}.rb").exists() else f"Formula/{token}.rb"


def version(token: str) -> str:
    text = (ROOT / path(token)).read_text(encoding="utf-8")
    m = re.search(r'^  version "([^"]+)"$', text, re.M)
    return m.group(1) if m else "?"


def changed(token: str) -> bool:
    diff = subprocess.run(
        ["git", "diff", "--quiet", "--", path(token)], cwd=ROOT, check=False
    )
    return diff.returncode != 0


def tree(path: str) -> str:
    return subprocess.run(["git", "rev-parse", f"HEAD:{path}"], cwd=ROOT, capture_output=True, text=True).stdout.strip()


def fingerprint(token: str, error: str = "") -> str:
    """What a test of this package would test, as a short hash.

    The package file as bumped, plus everything that decides how it is tested:
    the workflows and actions, and the scripts. For a bump script that failed,
    the error it ended on stands in for the test result, so a different error
    is a different failure.
    """
    h = hashlib.sha256()
    for part in ((ROOT / path(token)).read_bytes(), tree(".github").encode(), tree("scripts").encode(),
                 error.encode()):
        h.update(part + b"\0")
    return h.hexdigest()[:16]


def last_lines(output: str, n: int = 3) -> str:
    """The error a bump script ended on, without the retry chatter before it."""
    lines = [line for line in output.splitlines() if line.strip() and "retrying in" not in line]
    return "\n".join(lines[-n:])


def reported_failures() -> dict[str, dict]:
    """The open bump issues; empty, so that everything is tested, if they cannot be read."""
    if os.environ.get("RETEST_ALL") == "true":
        print("started by hand: retesting everything, reported or not")
        return {}
    try:
        return report_ci.open_issues()
    except Exception as error:  # noqa: BLE001 — testing too much is the safe side
        print(f"::warning::could not read the open issues, so nothing is skipped: {error}")
        return {}


def main() -> None:
    if len(sys.argv) < 3 or sys.argv[1] not in KINDS:
        sys.exit(f"usage: {sys.argv[0]} {{{','.join(KINDS)}}} <token>...")
    kind, tokens = sys.argv[1], sys.argv[2:]
    issues = reported_failures()
    today = datetime.date.today()

    moved, broken, known, prints = [], [], [], {}
    for token in tokens:
        print(f"::group::{token}", flush=True)
        # Captured as well as shown, so a failure's last words can tell one
        # failure from another.
        result = subprocess.run([sys.executable, *map(str, KINDS[kind](token))], cwd=ROOT, check=False,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        print(result.stdout, end="", flush=True)
        print("::endgroup::", flush=True)
        if result.returncode != 0:
            print(f"::error::{token}: its bump script failed; the others carry on")
            broken.append(token)
            prints[token] = fingerprint(token, last_lines(result.stdout))
        elif changed(token):
            prints[token] = fingerprint(token)
            issue = issues.get(f"{token}: {report_ci.SOURCES['bump'][0]}")
            if report_ci.already_reported(issue, prints[token], today):
                candidate = version(token)
                # Put the file back, so the candidate leaves it out entirely.
                subprocess.run(["git", "checkout", "--", path(token)], cwd=ROOT, check=True)
                print(f"::notice::{token}: {candidate} would be the candidate that already failed and was "
                      f"reported in #{issue['number']}; not retesting it")
                known.append(token)
                del prints[token]
            else:
                moved.append(token)

    message = ", ".join(f"{t} {version(t)}" for t in moved)
    outputs = {
        "moved": " ".join(moved), "broken": " ".join(broken), "known": " ".join(known),
        "fingerprints": " ".join(f"{t}={fp}" for t, fp in prints.items()), "message": message,
    }
    for key, value in outputs.items():
        print(f"{key}: {value or '-'}")
    if "GITHUB_OUTPUT" in os.environ:
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as out:
            for key, value in outputs.items():
                out.write(f"{key}={value}\n")


if __name__ == "__main__":
    main()
