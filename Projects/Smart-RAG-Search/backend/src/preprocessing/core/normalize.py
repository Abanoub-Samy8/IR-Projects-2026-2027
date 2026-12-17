"""Normalization unit.

Course ref: Section2.ipynb - normalize before stop-word removal.
"""

from __future__ import annotations

import re


def normalize_case(tokens: list[str]) -> list[str]:
    """Lowercase and normalize tokens.

    - lowercases
    - keeps alphanumeric/apostrophe content
    - removes empty/punctuation-only tokens
    """
    normalized: list[str] = []
    for token in tokens:
        t = token.lower().strip()
        t = re.sub(r"[^a-z0-9']+", "", t)
        t = t.strip("'")
        if not t:
            continue
        if any(ch.isalnum() for ch in t):
            normalized.append(t)
    return normalized
