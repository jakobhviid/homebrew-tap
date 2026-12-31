#!/usr/bin/env python3
"""Keep one GitHub issue open per package that an unattended run finds broken.

The bumps, the audit, the formula check and the freshness check run with
nobody watching, and a red run is easy to miss — or, failing daily, easy to
stop seeing. This turns their outcome into issues instead: the first failure
opens one (`<key>: bump failing`, `<key>: behind upstream`, and so on),
each later failure rewrites that issue's body (an edit notifies nobody, so a
package broken for a week costs one notification, not seven), and the next run
that finds the package healthy closes it. The open issues with the
`ci-failure` label are the whole list of what needs a human.

A key is a cask token wherever the failure can be pinned on one cask. Where it
cannot — Proton's bump script stops at the first feed it cannot read,
before saying which — the key is the pipeline's own name, so the failure
is still reported once rather than not at all.

Usage (from a workflow job that `needs:` the jobs it reports on; the bumps and
the formula gate report through scripts/finish.py, which imports this):
    scripts/report-ci.py audit --pipeline tap --results-dir audit-results --legs 2
    scripts/report-ci.py formula --pipeline Formulae --tokens "temper grove"
    scripts/report-ci.py freshness --livecheck livecheck.json \
        --state-in previous.json --state-out current.json [--dry-run]

`formula` reads the `needs` context from $NEEDS (`toJSON(needs)`) and this
run's job list; `audit` reads the per-architecture failure lists the
audit legs uploaded; `freshness` reads `brew livecheck --json` output plus the
state the previous run left behind. All talk to GitHub through the `gh` CLI
with $GH_TOKEN, except under --dry-run.
"""

from __future__ import annotations

import argparse
import datetime
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CASK_DIR = ROOT / "Casks"

LABEL = "ci-failure"
# State carried in the issue body, so a later run can say how long a package has
# been failing without anything stored outside the issue itself:
#   first   the day it started failing; runs, how many runs in a row since.
#   covers  the casks a pipeline-level issue speaks for, so the freshness check
#           can tell that a cask's lag is already reported.
#   tried   the fingerprint of what failed (see propose.py), so a later run can
#           tell it would only be testing the same thing again.
#   told    the last day a failure of this key turned a run red, which is what
#           emails someone.
MARKER = re.compile(r"<!-- ci-failure ((?:\w+=\S+ ?)+)-->")
# A failure already reported goes quiet, but not for ever: a week after the
# last red run it turns a run red again, as a reminder that it is still open.
REMIND_DAYS = 7


def marker(issue: dict | None) -> dict[str, str]:
    """The state an issue body carries, as a dict; empty when there is none."""
    m = MARKER.search((issue or {}).get("body") or "")
    return dict(field.split("=", 1) for field in m.group(1).split()) if m else {}


def told_recently(state: dict[str, str], today: datetime.date) -> bool:
    try:
        told = datetime.date.fromisoformat(state["told"])
    except (KeyError, ValueError):
        return False
    return (today - told).days < REMIND_DAYS


def already_reported(issue: dict | None, fingerprint: str, today: datetime.date) -> bool:
    """Whether this exact failure was reported recently enough to stay quiet.

    Only an identical one: a different fingerprint (a new upstream version, a
    changed cask, a changed workflow) is news, and so is any failure without a
    fingerprint, which is how every caller other than the bumps reports.
    """
    state = marker(issue)
    return bool(fingerprint) and state.get("tried") == fingerprint and told_recently(state, today)

# source -> (title suffix, what the body calls the run). The bump and audit
# titles are matched against open issues, so changing one orphans those.
SOURCES = {
    "bump": ("bump failing", "bump"),
    "audit": ("audit failing", "audit"),
    "freshness": ("behind upstream", "freshness check"),
    "formula": ("formula check failing", "formula check"),
}


# What gh prints when GitHub, or the way to it, failed rather than refused: a
# 5xx, a rate limit, or a connection that dropped or never came up.
TRANSIENT_GH = re.compile(
    r"HTTP (5\d\d|429)|rate limit|timed? ?out|timeout|connection (reset|refused)|"
    r"\bEOF\b|TLS handshake|no such host|could not resolve|temporary failure",
    re.IGNORECASE,
)
GH_PAUSES = (10, 30, 60, 120)


def gh(*args: str) -> str:
    """Run gh, riding out GitHub's transient failures.

    Why: this runs at the end of a pipeline that has already done its work, so
    a GitHub API hiccup here would turn a healthy run red and email someone
    about nothing. Only what looks transient is retried; anything else (a bad
    argument, a permission error) fails at once, as before.
    """
    for pause in (*GH_PAUSES, None):
        result = subprocess.run(["gh", *args], capture_output=True, text=True)
        if result.returncode == 0:
            return result.stdout
        if pause is None or not TRANSIENT_GH.search(result.stderr):
            raise subprocess.CalledProcessError(result.returncode, ["gh", *args], result.stdout, result.stderr)
        print(f"gh {args[0]}: {result.stderr.strip()}; retrying in {pause}s", file=sys.stderr, flush=True)
        time.sleep(pause)
    raise AssertionError("unreachable")


def run_url() -> str:
    return (
        f"{os.environ['GITHUB_SERVER_URL']}/{os.environ['GITHUB_REPOSITORY']}"
        f"/actions/runs/{os.environ['GITHUB_RUN_ID']}"
    )


def run_jobs() -> list[dict]:
    """This run's jobs so far, with their names and conclusions."""
    path = (
        f"repos/{os.environ['GITHUB_REPOSITORY']}/actions/runs/{os.environ['GITHUB_RUN_ID']}"
        f"/attempts/{os.environ.get('GITHUB_RUN_ATTEMPT', '1')}/jobs?per_page=100"
    )
    return json.loads(gh("api", path))["jobs"]


def job_subject(name: str) -> str:
    """The first matrix value in a job name: `cask (proton-mail-linux, ...)` -> proton-mail-linux."""
    m = re.search(r"\(([^,)]+)", name)
    return m.group(1).strip() if m else ""


def judge_formula(pipeline: str, tested: list[str], needs: dict) -> tuple[list[str], list[str]]:
    """Return (failed, healthy) keys from this run's per-formula test jobs.

    The jobs are named `formula (<name>, <runner>)`, so each failure belongs to
    one formula. A formula counts as healthy only when every platform's job for
    it finished cleanly; a cancelled one vouches for nothing.
    """
    if needs["select"]["result"] != "success":
        return ([pipeline] if needs["select"]["result"] == "failure" else []), []
    jobs = [j for j in run_jobs() if j["name"].startswith("formula (")]
    failed = sorted({job_subject(j["name"]) for j in jobs if j["conclusion"] == "failure"})
    unfinished = {job_subject(j["name"]) for j in jobs if j["conclusion"] not in ("success", "failure")}
    if any(f not in tested for f in failed):
        # A failed job this run did not mean to test: the matrix itself broke.
        return [pipeline, *(f for f in failed if f in tested)], []
    return failed, [pipeline, *(f for f in tested if f not in failed and f not in unfinished)]


def judge_audit(pipeline: str, results_dir: Path, legs: int) -> tuple[list[str], list[str]]:
    """Return (failed, healthy) keys from the per-architecture audit results."""
    tokens = sorted(p.stem for p in CASK_DIR.glob("*.rb"))
    files = sorted(results_dir.glob("**/failed.txt")) if results_dir.exists() else []
    failed = sorted({t for f in files for t in f.read_text(encoding="utf-8").split()})
    if len(files) < legs:
        # A leg died before its loop wrote a result, so its casks were never
        # checked: report that, and vouch for no cask on the strength of it.
        return [pipeline, *failed], []
    return failed, [pipeline, *(t for t in tokens if t not in failed)]


def judge_freshness(
    livecheck: Path, state_in: Path, state_out: Path
) -> tuple[list[str], list[str], dict[str, str], dict[str, str]]:
    """Return (failed, healthy, details, unchecked) from one livecheck pass.

    A package counts as failed only when it was behind on the previous run too
    *and* its version here has not moved since. Behind once is normal: upstream
    can ship between a bump and this check, and scheduled runs fire hours late,
    so a bump can land after this check rather than before it. And a package
    that releases daily can be behind on every run while its pipeline works,
    moving one version each day. What marks a stuck pipeline is a package left
    behind on the same version. The first run has no previous state and only
    records.
    """
    behind, healthy, details, unchecked = [], [], {}, {}
    current: dict[str, str] = {}
    for entry in json.loads(livecheck.read_text(encoding="utf-8")):
        name = (entry.get("formula") or entry.get("cask") or "?").split("/")[-1]
        version = entry.get("version")
        if entry.get("status") in ("error", "skipped") or not version:
            unchecked[name] = "; ".join(entry.get("messages") or []) or entry.get("status", "no version")
        elif version.get("outdated"):
            behind.append(name)
            current[name] = str(version["current"])
            details[name] = f"The tap has {version['current']}; upstream is at {version['latest']}."
        else:
            healthy.append(name)

    # The state is each behind package's version here, keyed by package.
    previous = json.loads(state_in.read_text(encoding="utf-8")) if state_in.exists() else {}
    state_out.write_text(json.dumps(current, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    failed = [n for n in behind if previous.get(n) == current[n]]
    return failed, healthy, details, unchecked


def summarize(
    failed: list[str], healthy: list[str], behind: list[str],
    unchecked: dict[str, str], details: dict[str, str],
) -> None:
    """Write the freshness picture to the run's summary page."""
    total = len(healthy) + len(behind) + len(unchecked)
    lines = [
        "## Freshness", "",
        f"{total} packages: {len(healthy)} at upstream's latest, {len(behind)} behind, "
        f"{len(unchecked)} not checkable.", "",
    ]
    for name in behind:
        state = "stuck since the last run — reported" if name in failed else "waiting a run"
        lines.append(f"- **{name}**: {details[name]} ({state})")
    if healthy:
        lines += ["", f"At upstream's latest: {', '.join(sorted(healthy))}"]
    if unchecked:
        lines += ["", "Not checkable (no issue is opened for these):", ""]
        lines += [f"- **{name}**: {why}" for name, why in sorted(unchecked.items())]
    text = "\n".join(lines) + "\n"
    print(text)
    if "GITHUB_STEP_SUMMARY" in os.environ:
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as out:
            out.write(text)


def open_issues() -> dict[str, dict]:
    issues = json.loads(
        gh("issue", "list", "--label", LABEL, "--state", "open", "--limit", "200",
           "--json", "number,title,body")
    )
    return {i["title"]: i for i in issues}


def body(
    key: str, source: str, first: str, runs: int, url: str, today: str,
    detail: str = "", covers: list[str] | None = None,
    tried: str = "", told: str = "", note: str = "",
) -> str:
    times = "once" if runs == 1 else f"{runs} runs in a row"
    state = f"first={first} runs={runs}" + (f" covers={','.join(covers)}" if covers else "")
    state += (f" tried={tried}" if tried else "") + (f" told={told}" if told else "")
    return (
        f"<!-- ci-failure {state} -->\n"
        f"**{key}** has failed its unattended {SOURCES[source][1]} {times}, first on {first}.\n\n"
        + (f"{detail}\n\n" if detail else "")
        + f"Latest failing run: {url} ({today})\n\n"
        + (f"{note}\n\n" if note else "")
        + "Releases of every other package carry on. This issue updates itself on each "
        "failing run and closes on the next run that passes, so there is nothing to do "
        "here unless it stays open.\n"
    )


QUIET_NOTE = (
    "This run found the same failure as the one reported on {told}, so it did not turn red "
    "and email anyone again. It does when the failure changes (upstream releases again, or "
    "the package or the workflows change), and as a reminder {days} days after {told}. "
    "Run the workflow by hand to retest now."
)


def report(
    source: str, failed: list[str], healthy: list[str],
    details: dict[str, str] | None = None, covers: dict[str, list[str]] | None = None,
    fingerprints: dict[str, str] | None = None, known: list[str] | None = None,
) -> list[str]:
    """Open, update and close issues; return the failures that are news.

    `fingerprints` identifies what each failure was a failure of, and `known`
    lists packages this run did not retest because the identical candidate is
    already reported (propose.py). A failure is news, and the caller should
    turn the run red, unless it is the same one reported within REMIND_DAYS.
    """
    # A single-cask pipeline is keyed by its cask, so the same key can arrive
    # twice; a failure anywhere outranks a pass.
    failed = list(dict.fromkeys(failed))
    known = [k for k in dict.fromkeys(known or []) if k not in failed]
    healthy = [k for k in dict.fromkeys(healthy) if k not in failed and k not in known]
    url, date = run_url(), datetime.date.today()
    today = date.isoformat()
    existing = open_issues()
    details, covers, fingerprints = details or {}, covers or {}, fingerprints or {}
    suffix = SOURCES[source][0]
    news: list[str] = []

    if source == "freshness":
        # A package whose bump or formula check is already reported failing is
        # behind for that reason; a second issue would say the same thing twice.
        reported = set()
        for title, issue in existing.items():
            if title.endswith((f": {SOURCES['bump'][0]}", f": {SOURCES['formula'][0]}")):
                reported.add(title.rsplit(": ", 1)[0])
                if covered := marker(issue).get("covers"):
                    reported.update(covered.split(","))
        for key in [k for k in failed if k in reported]:
            print(f"already reported by its bump: {key}")
        failed = [k for k in failed if k not in reported]

    if failed:
        # `--force` makes this idempotent, and creating it on demand means the
        # label needs no setup by hand in a fresh fork or after a deletion.
        gh("label", "create", LABEL, "--force", "--color", "B60205",
           "--description", "An unattended CI run is failing; closes itself when it passes")

    for key in failed:
        title = f"{key}: {suffix}"
        issue = existing.get(title)
        fingerprint = fingerprints.get(key, "")
        if issue is None:
            gh("issue", "create", "--title", title, "--label", LABEL,
               "--body", body(key, source, today, 1, url, today, details.get(key, ""), covers.get(key),
                              tried=fingerprint, told=today))
            print(f"opened: {title}")
            news.append(key)
            continue
        state = marker(issue)
        first, runs = state.get("first", today), int(state.get("runs", 0))
        if already_reported(issue, fingerprint, date):
            told = state["told"]
            note = QUIET_NOTE.format(told=told, days=REMIND_DAYS)
            print(f"same failure as reported on {told}; quiet: {title}")
        else:
            told, note = today, ""
            news.append(key)
        gh("issue", "edit", str(issue["number"]),
           "--body", body(key, source, first, runs + 1, url, today, details.get(key, ""), covers.get(key),
                          tried=fingerprint, told=told, note=note))
        print(f"updated #{issue['number']}: {title}")

    # Not retested, so not a new run of the failure: the count and the latest
    # failing run stay as they were, and only the note says it was looked at.
    for key in known:
        issue = existing.get(f"{key}: {suffix}")
        if issue is None:
            continue
        state = marker(issue)
        latest = re.search(r"Latest failing run: (\S+) \((\S+)\)", issue.get("body") or "")
        last_url, last_day = (latest.group(1), latest.group(2)) if latest else (url, today)
        note = (f"Checked again on {today}: nothing has changed since it failed, so the candidate would be "
                "identical to the one that failed, and it was not retested. "
                + QUIET_NOTE.format(told=state.get("told", today), days=REMIND_DAYS))
        gh("issue", "edit", str(issue["number"]),
           "--body", body(key, source, state.get("first", today), int(state.get("runs", 1)), last_url, last_day,
                          details.get(key, ""), covers.get(key), tried=state.get("tried", ""),
                          told=state.get("told", ""), note=note))
        print(f"not retested, already reported: {key}")

    for key in healthy:
        title = f"{key}: {suffix}"
        issue = existing.get(title)
        if issue is not None:
            gh("issue", "close", str(issue["number"]), "--comment", f"Passed in {url}. Closing.")
            print(f"closed #{issue['number']}: {title}")
    return news


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    # `bump` issues are reported by scripts/finish.py, which imports this.
    parser.add_argument("source", choices=["audit", "formula", "freshness"])
    parser.add_argument("--pipeline", help="bump/audit: key for failures no single cask owns")
    parser.add_argument("--tokens", default="", help="space-separated casks or formulae this run covers")
    parser.add_argument("--results-dir", type=Path, default=Path("audit-results"))
    parser.add_argument("--legs", type=int, default=1, help="audit jobs expected to report")
    parser.add_argument("--livecheck", type=Path, help="`brew livecheck --json` output")
    parser.add_argument("--state-in", type=Path, help="packages the previous run found behind")
    parser.add_argument("--state-out", type=Path, help="where to record this run's")
    parser.add_argument("--dry-run", action="store_true", help="judge only; touch no issues")
    args = parser.parse_args()

    if args.source in ("audit", "formula") and not args.pipeline:
        parser.error(f"{args.source} needs --pipeline")

    details: dict[str, str] = {}
    covers: dict[str, list[str]] = {}
    if args.source == "audit":
        failed, healthy = judge_audit(args.pipeline, args.results_dir, args.legs)
    elif args.source == "formula":
        failed, healthy = judge_formula(args.pipeline, args.tokens.split(), json.loads(os.environ["NEEDS"]))
    else:
        if not (args.livecheck and args.state_in and args.state_out):
            parser.error("freshness needs --livecheck, --state-in and --state-out")
        failed, healthy, details, unchecked = judge_freshness(args.livecheck, args.state_in, args.state_out)
        summarize(failed, healthy, sorted(details), unchecked, details)
    print(f"failed: {' '.join(failed) or '-'}")
    if not args.dry_run:
        report(args.source, failed, healthy, details, covers)


if __name__ == "__main__":
    main()
