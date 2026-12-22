#!/usr/bin/env python3
"""Bump a cask whose upstream publishes an electron-builder update feed.

A sibling to bump-cask.py and bump-proton.py rather than a generalisation of
either: those read GitHub's releases API and Proton's version.json, and this
reads the `latest-linux.yml` manifest electron-builder writes next to a release
for its own updater. That manifest is a stable, machine-readable pointer to the
current Linux build for any app that ships through a plain bucket or CDN:

    version: 1.13.0
    files:
      - url: vibe-1.13.0-x86_64-linux.AppImage
        sha512: <base64>
        size: 324325527
    path: vibe-1.13.0-x86_64-linux.AppImage

Only the top-level `version` and `path` are read, and with a regex rather than a
YAML parser, so nothing outside the standard library is needed on the runner. A
manifest whose top level no longer has both fails the run.

The manifest's own sha512 is checked against the download before the cask is
rewritten, so a half-published release (manifest moved, file not yet replaced)
fails here instead of pinning a hash of the wrong bytes.

Prints the new version to stdout when it changed something and leaves the file
untouched otherwise, so a caller can branch on `git diff`.

Usage:
    scripts/bump-electron.py Casks/mistral-vibe-app-linux.rb
    scripts/bump-electron.py Casks/mistral-vibe-app-linux.rb --check   # report only
"""

from __future__ import annotations

import base64
import hashlib
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

# cask stem -> (manifest URL, asset URL template). The template is filled with the
# manifest's version and checked against the URL its `path` resolves to, so a
# shape change upstream fails the run instead of silently pinning a URL that 404s.
APPS = {
    "mistral-vibe-app-linux": (
        # The bucket the official macOS cask downloads from. The app's own feed,
        # chat.mistral.ai/api/desktop/updates, is behind a Cloudflare challenge.
        "https://storage.googleapis.com/mistralai-ci-desktop-app/latest-linux.yml",
        "https://storage.googleapis.com/mistralai-ci-desktop-app/vibe-{version}-x86_64-linux.AppImage",
    ),
}

VERSION_RE = re.compile(r'^(?P<pre>  version ")(?P<version>[^"]*)(?P<post>")$', re.MULTILINE)
SHA_RE = re.compile(r'^(?P<pre>  sha256 ")(?P<sha>[0-9a-f]{64})(?P<post>")$', re.MULTILINE)

# Top-level keys only: the `files:` list repeats `sha512:` per entry, indented.
FEED_KEY_RE = r"^{key}:\s*['\"]?(?P<value>[^'\"\s]+)['\"]?\s*$"


def get(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": "jakobhviid-homebrew-tap"})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()


def feed_value(feed: str, key: str, manifest: str) -> str:
    match = re.search(FEED_KEY_RE.format(key=key), feed, re.MULTILINE)
    if not match:
        sys.exit(f"error: no top-level `{key}` in {manifest}")
    return match["value"]


def latest(manifest: str) -> tuple[str, str, str]:
    """Return (version, asset_url, sha512_base64) for the build the manifest names."""
    feed = get(manifest).decode("utf-8")
    version = feed_value(feed, "version", manifest)
    path = feed_value(feed, "path", manifest)
    sha512 = feed_value(feed, "sha512", manifest)
    # `path` is relative to the manifest, as electron-updater resolves it.
    return version, urllib.parse.urljoin(manifest, path), sha512


def hashes_of(url: str) -> tuple[str, str]:
    """Stream the asset through sha256 and sha512 at once; none of it is kept."""
    request = urllib.request.Request(url, headers={"User-Agent": "jakobhviid-homebrew-tap"})
    sha256, sha512 = hashlib.sha256(), hashlib.sha512()
    with urllib.request.urlopen(request, timeout=900) as response:
        while chunk := response.read(1 << 20):
            sha256.update(chunk)
            sha512.update(chunk)
    return sha256.hexdigest(), base64.b64encode(sha512.digest()).decode("ascii")


def main() -> None:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    check = "--check" in sys.argv[1:]
    if len(args) != 1:
        sys.exit(f"usage: {sys.argv[0]} <cask.rb> [--check]")

    cask = Path(args[0])
    if cask.stem not in APPS:
        sys.exit(f"error: {cask.stem} is not a cask this script knows")
    manifest, url_template = APPS[cask.stem]

    src = cask.read_text(encoding="utf-8")
    match = VERSION_RE.search(src)
    if not match:
        sys.exit(f"error: no top-level `version` stanza in {cask}")
    current = match.group("version")

    version, served_url, feed_sha512 = latest(manifest)

    # Why compare rather than trust: the cask interpolates its own URL from
    # `version`, so if upstream renames the file the cask would build a URL the
    # bucket no longer serves. Failing here says which shape changed; the
    # alternative is a green bump whose download 404s for everyone.
    expected_url = url_template.format(version=version)
    if expected_url != served_url:
        sys.exit(
            f"error: {cask.stem} URL shape changed upstream\n"
            f"  cask builds:   {expected_url}\n"
            f"  feed serves:   {served_url}\n"
            "Update the url stanza and this script's template together."
        )

    if current == version:
        print(f"{cask.stem} is up to date at {current}.")
        return
    print(f"{cask.stem}: {current} -> {version}", file=sys.stderr)
    if check:
        sys.exit(f"{cask.stem} is behind: {current} -> {version}")

    # Hash before rewriting, so a download failure leaves the cask untouched.
    sha256, sha512 = hashes_of(served_url)
    if sha512 != feed_sha512:
        sys.exit(
            f"error: {served_url} does not match the sha512 in {manifest}\n"
            "Upstream may be mid-publish; the next run will try again."
        )

    src = VERSION_RE.sub(lambda m: f"{m['pre']}{version}{m['post']}", src, count=1)
    src, n = SHA_RE.subn(lambda m: f"{m['pre']}{sha256}{m['post']}", src, count=1)
    if n != 1:
        sys.exit(f"error: could not rewrite the sha256 in {cask}")

    cask.write_text(src, encoding="utf-8")
    print(version)


if __name__ == "__main__":
    main()
