"""HTTP for the bump scripts, with the retries a scheduled run needs.

A bump runs unattended once a day, and every failure it reports opens an issue
and emails a human. Most of what has failed these runs without anything being
wrong is the network: a CDN answering 500 for a minute, a DNS lookup timing out,
a transfer stalling halfway. So every request here is retried with a growing
pause (about four minutes in all) before it counts as a failure, and only
errors that can pass on their own are retried: a 404 or a 403 is an answer,
and is raised at once.

Each bump script imports this from its own directory, which Python puts first
on the import path when it runs `scripts/<name>.py`.
"""

from __future__ import annotations

import hashlib
import http.client
import os
import sys
import time
import urllib.error
import urllib.request
from collections.abc import Callable
from typing import TypeVar

T = TypeVar("T")

USER_AGENT = "jakobhviid-homebrew-tap"
# Pauses before attempts 2 to 6: 4m30s in all, long enough to ride out the
# outages seen so far (the longest, a DNS failure on the runner, lasted ~3 min).
PAUSES = (10, 20, 40, 80, 120)
# 429 is a rate limit, and 408 a request timeout, both of which pass with time.
RETRY_STATUS = {408, 429}


def transient(error: BaseException) -> bool:
    """Whether trying again later could give a different answer."""
    if isinstance(error, urllib.error.HTTPError):
        return error.code >= 500 or error.code in RETRY_STATUS
    # URLError covers DNS failures and refused connections; the rest are a
    # connection dropping or stalling mid-transfer.
    return isinstance(
        error,
        (urllib.error.URLError, TimeoutError, ConnectionError, http.client.HTTPException, OSError),
    )


def retrying(what: str, attempt: Callable[[], T]) -> T:
    """Run `attempt` until it succeeds or fails for a reason waiting cannot fix."""
    for pause in (*PAUSES, None):
        try:
            return attempt()
        except Exception as error:  # noqa: BLE001 — narrowed by transient() below
            if pause is None or not transient(error):
                raise
            print(f"{what}: {error}; retrying in {pause}s", file=sys.stderr, flush=True)
            time.sleep(pause)
    raise AssertionError("unreachable")


def request(url: str) -> urllib.request.Request:
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    # A token lifts GitHub's 60/hour anonymous API limit. Sent to the API only:
    # it must not leak to a vendor's download server through a redirect.
    if url.startswith("https://api.github.com/") and (
        token := os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")
    ):
        req.add_header("Authorization", f"Bearer {token}")
    return req


def get(url: str, timeout: int = 60) -> bytes:
    """The body at `url`, retried through transient failures."""

    def attempt() -> bytes:
        with urllib.request.urlopen(request(url), timeout=timeout) as response:
            return response.read()

    return retrying(url, attempt)


def digests(url: str, *algorithms: str, timeout: int = 900) -> list[str]:
    """Stream `url` through each named hash without keeping it; hex digests in order.

    A transfer that breaks partway starts again from the beginning with fresh
    hashes, so a half-read file can never produce a digest.
    """

    def attempt() -> list[str]:
        hashes = [hashlib.new(name) for name in algorithms]
        with urllib.request.urlopen(request(url), timeout=timeout) as response:
            while chunk := response.read(1 << 20):
                for h in hashes:
                    h.update(chunk)
        return [h.hexdigest() for h in hashes]

    return retrying(url, attempt)


def is_missing(error: BaseException) -> bool:
    """A 404: what a release looks like while its assets are still uploading."""
    return isinstance(error, urllib.error.HTTPError) and error.code == 404
