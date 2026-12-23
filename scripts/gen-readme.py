#!/usr/bin/env python3
"""Regenerate the tool catalog table in README.md from Formula/*.rb and Casks/*.rb.

The formulae and casks are the single source of truth. This script mirrors each
one's `desc`, `homepage`, and platform support into the table between the
`<!-- BEGIN TOOLS ... -->` and `<!-- END TOOLS -->` markers in README.md, so the
catalog can never drift out of sync with what the tap actually ships.

A formula with a `# tap: unlisted` line installs like any other but stays out of
the table (a personal tool that is not offered to anyone).

Usage:
    scripts/gen-readme.py           # rewrite README.md in place
    scripts/gen-readme.py --check   # exit non-zero if README.md is out of date
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FORMULA_DIR = ROOT / "Formula"
CASK_DIR = ROOT / "Casks"
README = ROOT / "README.md"

BEGIN = "<!-- BEGIN TOOLS (auto-generated from Formula/*.rb and Casks/*.rb — do not edit by hand) -->"
END = "<!-- END TOOLS -->"

# A formula carrying this line is left out of the table.
UNLISTED = re.compile(r"^# tap: unlisted$", re.MULTILINE)

# Platform arch guards used inside on_macos / on_linux blocks.
ARCH_LABELS = {"on_intel": "x86_64", "on_arm": "arm64"}
ARCH_ORDER = ["x86_64", "arm64"]

# Casks have no bottles, so their platform support is spelled out by the
# architecture-keyed `sha256` stanza instead of on_macos/on_linux blocks.
CASK_SHA_KEYS = {
    "arm": ("macOS", "arm64"),
    "intel": ("macOS", "x86_64"),
    "x86_64": ("macOS", "x86_64"),
    "arm64_linux": ("Linux", "arm64"),
    "x86_64_linux": ("Linux", "x86_64"),
}


def field(src: str, name: str) -> str | None:
    """First top-level `<name> "value"` string in the file (e.g. desc, homepage)."""
    m = re.search(rf'^\s*{name}\s+"([^"]*)"', src, re.MULTILINE)
    return m.group(1) if m else None


def summarize(oses: dict[str, set[str]]) -> str:
    """Render an {OS: {arch, ...}} map as a readable platform string."""
    if not oses:
        return "—"

    def fmt(archs: set[str]) -> str:
        return ", ".join(sorted(archs, key=ARCH_ORDER.index))

    # If every OS supports the same arches, factor them out: "macOS, Linux (x86_64, arm64)".
    if len({frozenset(a) for a in oses.values()}) == 1:
        archs = next(iter(oses.values()))
        return ", ".join(oses) + (f" ({fmt(archs)})" if archs else "")
    # Otherwise annotate each OS with its own arches.
    return " · ".join(
        f"{os}{f' ({fmt(a)})' if a else ''}" for os, a in oses.items()
    )


def platforms(src: str) -> str:
    """Platform summary for a formula, from its on_macos/on_linux + arch guards."""
    oses: dict[str, set[str]] = {}
    current: str | None = None
    for line in src.splitlines():
        s = line.strip()
        if s.startswith("on_macos"):
            current = "macOS"
            oses.setdefault(current, set())
        elif s.startswith("on_linux"):
            current = "Linux"
            oses.setdefault(current, set())
        elif current is not None:
            for token, label in ARCH_LABELS.items():
                if s.startswith(token):
                    oses[current].add(label)
    # A Linux-only formula keeps one architecture's download at the top level, outside on_linux (Homebrew needs a url
    # on every platform just to parse it), and guards only the other: the top-level url's architecture counts too.
    if re.search(r"^\s*depends_on :linux\b", src, re.MULTILINE):
        default = field(src, "url") or ""
        linux = oses.setdefault("Linux", set())
        if "x86_64" in default:
            linux.add("x86_64")
        elif "aarch64" in default or "arm64" in default:
            linux.add("arm64")
    return summarize(oses)


def cask_platforms(src: str) -> str:
    """Platform summary for a cask, from its `sha256` keys narrowed by `depends_on`."""
    oses: dict[str, set[str]] = {}
    for key, (os_name, arch) in CASK_SHA_KEYS.items():
        # The keys after the first sit on continuation lines, so match either.
        if re.search(rf'^\s*(?:sha256\s+)?{key}:\s', src, re.MULTILINE):
            oses.setdefault(os_name, set()).add(arch)

    # A cask with a part per system (verso) carries a bare `sha256` inside each of
    # its on_macos and on_linux blocks: each names its OS, narrowed by the block's
    # own `depends_on arch:`; a Mac part without one is a universal app. A part
    # built for each architecture (vox-nubis) has an on_arm and an on_intel block
    # in it instead, each with its own `sha256`.
    if not oses:
        for os_name, block in (("macOS", "on_macos"), ("Linux", "on_linux")):
            part = re.search(rf"^  {block} do\n(.*?)^  end$", src, re.MULTILINE | re.DOTALL)
            nested = {ARCH_LABELS[guard] for guard in ARCH_LABELS if part and re.search(
                rf'^    {guard} do\n(?:(?!^    end$).)*^      sha256\s+"', part.group(1), re.MULTILINE | re.DOTALL)}
            if nested:
                oses[os_name] = nested
            elif part and re.search(r'^    sha256\s+"', part.group(1), re.MULTILINE):
                archs = {arch for pattern, arch in ((r":x86_64\b", "x86_64"), (r":arm64\b", "arm64"))
                         if re.search(rf"^    depends_on\s+arch:\s+{pattern}", part.group(1), re.MULTILINE)}
                oses[os_name] = archs or ({"x86_64", "arm64"} if os_name == "macOS" else set())

    # A top-level `depends_on :linux` / `depends_on macos:` gate is authoritative:
    # it can rule out an OS whose arch keys are present, and stands alone for a
    # cask whose sha256 is a single universal hash. One nested in an on_macos or
    # on_linux block (indented further) only narrows that OS, so it is no gate.
    def gated(pattern: str) -> bool:
        return re.search(rf"^  depends_on\s+{pattern}", src, re.MULTILINE) is not None

    for os_name, pattern in (("Linux", r"(?::linux\b|linux:)"), ("macOS", r"(?::macos\b|macos:)")):
        if gated(pattern):
            oses = {k: v for k, v in oses.items() if k == os_name} or {os_name: set()}
            # A single-architecture cask carries ONE bare `sha256` — arch-keying
            # it would leave `brew audit` on the other architecture with no hash
            # at all — so the architecture is stated by `depends_on arch:` and
            # that is where it has to be read from. Without this the row says
            # just "Linux" for a cask that only runs on one of the two.
            if not oses[os_name]:
                for arch_pattern, arch in ((r":x86_64\b", "x86_64"), ((r":arm64\b"), "arm64")):
                    if re.search(rf"^  depends_on\s+arch:\s+{arch_pattern}", src, re.MULTILINE):
                        oses[os_name].add(arch)
            break
    else:
        # No gate and no arch keys means an unrestricted single-hash cask, which
        # in practice is macOS-only — that's what a plain `cask` with an `app`
        # stanza is. Flag anything else so it can't be silently mislabelled.
        if not oses:
            return "—"

    return summarize(oses)


def cell(text: str) -> str:
    return text.replace("|", "\\|").strip()


def build_table() -> str:
    rows = ["| Tool | What it does | Platforms |", "| --- | --- | --- |"]
    entries = [(rb, platforms) for rb in FORMULA_DIR.glob("*.rb")]
    entries += [(rb, cask_platforms) for rb in CASK_DIR.glob("*.rb")]
    for rb, platform_fn in sorted(entries, key=lambda e: e[0].stem):
        src = rb.read_text(encoding="utf-8")
        if UNLISTED.search(src):
            continue
        name = rb.stem
        home = field(src, "homepage")
        label = f"[{name}]({home})" if home else f"`{name}`"
        rows.append(f"| {label} | {cell(field(src, 'desc') or '')} | {cell(platform_fn(src))} |")
    return "\n".join(rows)


def render(readme: str, table: str) -> str:
    pattern = re.compile(re.escape(BEGIN) + r".*?" + re.escape(END), re.DOTALL)
    if not pattern.search(readme):
        sys.exit(f"error: markers not found in {README}. Expected:\n{BEGIN}\n...\n{END}")
    return pattern.sub(lambda _: f"{BEGIN}\n{table}\n{END}", readme)


def main() -> None:
    check = "--check" in sys.argv[1:]
    readme = README.read_text(encoding="utf-8")
    updated = render(readme, build_table())
    if readme == updated:
        print("README.md is already in sync with the formulae and casks.")
        return
    if check:
        sys.exit("README.md is out of date — run scripts/gen-readme.py")
    README.write_text(updated, encoding="utf-8")
    print("README.md tool list updated.")


if __name__ == "__main__":
    main()
