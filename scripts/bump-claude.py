#!/usr/bin/env python3
"""Bump the Claude Desktop cask to the newest build in Anthropic's apt repository.

A sibling to bump-cask.py rather than a case in it: that script reads GitHub
releases, and Anthropic publishes Claude Desktop for Linux only as a .deb in its
own apt repository. The repository's Packages index lists every version still in
the pool with its filename and SHA256, one index per architecture:

    https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages

So the hashes come from the index, which is what apt itself verifies the .deb
against, and nothing has to download the 200 MB packages here.

The cask pins both architectures, so a version moves only once both indexes
carry it. Should Anthropic publish one architecture ahead of the other, the cask
stays where it is until the second one arrives.

Prints the new version to stdout when it changed something and leaves the file
untouched otherwise, so a caller can branch on `git diff`.

Usage:
    scripts/bump-claude.py Casks/claude-desktop-linux.rb
    scripts/bump-claude.py Casks/claude-desktop-linux.rb --check   # report only
"""

from __future__ import annotations

import re
import sys
import urllib.request
from pathlib import Path

REPO = "https://downloads.claude.ai/claude-desktop/apt/stable"
PACKAGE = "claude-desktop"

# The cask's sha256 key for each Debian architecture.
ARCHES = {"amd64": "x86_64_linux", "arm64": "arm64_linux"}

# What the cask's `url` stanza builds, relative to the repository root. Checked
# against the index's own Filename, so a pool layout change upstream fails the
# run instead of silently pinning a URL that 404s.
FILENAME_TEMPLATE = "pool/main/c/claude-desktop/claude-desktop_{version}_{arch}.deb"

VERSION_SHAPE = re.compile(r"^\d+(?:\.\d+)+$")
VERSION_RE = re.compile(r'^(?P<pre>  version ")(?P<version>[^"]*)(?P<post>")$', re.MULTILINE)


def sha_pattern(key: str) -> re.Pattern[str]:
    # The second key sits on a continuation line, so `sha256 ` is optional.
    return re.compile(
        rf'^(?P<pre>\s*(?:sha256 )?{key}:\s+")(?P<sha>[0-9a-f]{{64}})(?P<post>")', re.MULTILINE
    )


def get(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": "jakobhviid-homebrew-tap"})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()


def packages(arch: str) -> dict[str, dict[str, str]]:
    """The index's claude-desktop entries for one architecture, by version."""
    text = get(f"{REPO}/dists/stable/main/binary-{arch}/Packages").decode("utf-8")
    found: dict[str, dict[str, str]] = {}
    # Stanzas are separated by blank lines; continuation lines (a leading space)
    # only occur in fields this script does not read.
    for stanza in re.split(r"\n\s*\n", text):
        fields = dict(
            line.split(":", 1) for line in stanza.splitlines() if line and not line[0].isspace() and ":" in line
        )
        fields = {k.strip(): v.strip() for k, v in fields.items()}
        if fields.get("Package") != PACKAGE:
            continue
        version = fields.get("Version", "")
        # A Debian epoch or revision would need the cask's url to change shape,
        # so refuse it rather than build a filename the pool does not have.
        if not VERSION_SHAPE.match(version):
            sys.exit(
                f"error: {arch} index lists {PACKAGE} {version!r}, which is not a plain dotted version.\n"
                "Update the cask's url stanza and this script's FILENAME_TEMPLATE together."
            )
        found[version] = fields
    if not found:
        sys.exit(f"error: the {arch} index lists no {PACKAGE} package")
    return found


def key(version: str) -> tuple[int, ...]:
    return tuple(int(part) for part in version.split("."))


def main() -> None:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    check = "--check" in sys.argv[1:]
    if len(args) != 1:
        sys.exit(f"usage: {sys.argv[0]} <cask.rb> [--check]")

    cask = Path(args[0])
    src = cask.read_text(encoding="utf-8")

    match = VERSION_RE.search(src)
    if not match:
        sys.exit(f"error: no top-level `version` stanza in {cask}")
    current = match.group("version")

    indexes = {arch: packages(arch) for arch in ARCHES}
    common = set.intersection(*(set(index) for index in indexes.values()))
    if not common:
        sys.exit("error: no version is published for every architecture")
    latest = max(common, key=key)
    newest = max((v for index in indexes.values() for v in index), key=key)
    if newest != latest:
        print(f"note: {newest} is not yet published for every architecture; using {latest}", file=sys.stderr)

    shas = {}
    for arch, cask_key in ARCHES.items():
        entry = indexes[arch][latest]
        # Why compare rather than trust: the cask interpolates its own URL from
        # `version` and `arch`, so if the pool moves or renames its files, the
        # cask would build a URL the repository no longer serves.
        expected = FILENAME_TEMPLATE.format(version=latest, arch=arch)
        if entry.get("Filename") != expected:
            sys.exit(
                f"error: {cask.stem} URL shape changed upstream\n"
                f"  cask builds:  {expected}\n"
                f"  index serves: {entry.get('Filename')}\n"
                "Update the url stanza and this script's FILENAME_TEMPLATE together."
            )
        sha = entry.get("SHA256", "")
        if not re.fullmatch(r"[0-9a-f]{64}", sha):
            sys.exit(f"error: the {arch} index has no SHA256 for {PACKAGE} {latest}")
        shas[cask_key] = sha

    pinned = {k: m["sha"] for k in ARCHES.values() if (m := sha_pattern(k).search(src))}
    if current == latest and pinned == shas:
        print(f"{cask.stem} is up to date at {current}.")
        return
    if current == latest:
        print(f"{cask.stem}: {current} was published again with new hashes", file=sys.stderr)
    else:
        print(f"{cask.stem}: {current} -> {latest}", file=sys.stderr)
    if check:
        sys.exit(f"{cask.stem} is behind: {current} -> {latest}")

    src = VERSION_RE.sub(lambda m: f"{m['pre']}{latest}{m['post']}", src, count=1)
    for cask_key, sha in shas.items():
        src, n = sha_pattern(cask_key).subn(lambda m, sha=sha: f"{m['pre']}{sha}{m['post']}", src, count=1)
        if n != 1:
            sys.exit(f"error: could not rewrite the {cask_key} hash in {cask}")

    cask.write_text(src, encoding="utf-8")
    print(latest)


if __name__ == "__main__":
    main()
