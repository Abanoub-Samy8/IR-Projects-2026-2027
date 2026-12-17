"""Stable host -> worker mapping, reused from Assignment 3. Owner: Sara Ahmed.

Study before coding:
  - Assignment 03 - Web Crawling (Part 1): the hash(hostname) mod K rule.
Use a stable digest, never Python's salted ``hash()``.
"""

from __future__ import annotations

import hashlib

from src.utils import config


def stable_hash(value: str) -> int:
    """Return a stable SHA-256 integer for ``value``.

    Assignment 03 contract:
        digest = hashlib.sha256(value.encode("utf-8")).digest()
        return int.from_bytes(digest, byteorder="big")
    """
    digest = hashlib.sha256(value.encode("utf-8")).digest()
    return int.from_bytes(digest, byteorder="big")


def worker_for(host: str, workers: int = config.WORKERS_K) -> int:
    """Return ``stable_hash(host) % workers`` (Assignment 03 rule)."""
    if workers <= 0:
        raise ValueError("workers must be > 0")
    return stable_hash(host) % workers
