"""Checksum -> SimHash -> fingerprint dedup. Owner: Hazem Shreif.

Study before coding:
  - duplicate_detection.py - Assignment 4: checksum, SimHash and Hamming code.
Port that code; do not rewrite it.
"""

from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path

from src.utils import config


def words(text: str) -> list[str]:
    return re.findall(r"[a-z0-9]+", text.lower())


def checksum(text: str) -> str:
    """SHA-256 digest of clean text (exact duplicates)."""
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def stable_hash(value: str) -> int:
    """Deterministic 64-bit hash (Python hash() is salted per process)."""
    digest = hashlib.sha256(value.encode("utf-8")).digest()
    return int.from_bytes(digest[:8], "big")


def simhash64(tokens: list[str], bits: int = config.SIMHASH_BITS) -> int:
    """64-bit SimHash; Hamming <= SIMHASH_MAX_DIST means near duplicate."""
    weights: dict[str, int] = {}
    for token in tokens:
        weights[token] = weights.get(token, 0) + 1

    vector = [0] * bits
    for token, weight in sorted(weights.items()):
        h = stable_hash(token)
        for i in range(bits):
            if (h >> i) & 1:
                vector[i] += weight
            else:
                vector[i] -= weight

    value = 0
    for i in range(bits):
        if vector[i] > 0:
            value |= 1 << i
    return value


def hamming(a: int, b: int) -> int:
    """Hamming distance between two 64-bit fingerprints."""
    return bin(a ^ b).count("1")


def _page_text(page: dict) -> str:
    return str(page.get("text") or "")


def dedup(pages: list[dict]) -> tuple[list[dict], dict]:
    """Return (kept pages, report) after exact then near dedup."""
    kept: list[dict] = []
    seen_checksums: dict[str, str] = {}
    kept_hashes: list[tuple[str, int]] = []  # (page_id, simhash)
    report = {
        "input_pages": len(pages),
        "kept_pages": 0,
        "exact_duplicates": [],
        "near_duplicates": [],
        "max_hamming_distance": config.SIMHASH_MAX_DIST,
    }

    for page in pages:
        text = _page_text(page)
        pid = str(page.get("page_id") or page.get("doc_path") or page.get("url") or len(kept))
        csum = checksum(text)
        if csum in seen_checksums:
            report["exact_duplicates"].append({"page_id": pid, "duplicate_of": seen_checksums[csum], "checksum": csum})
            continue

        tokens = words(text)
        sh = simhash64(tokens)
        near_of = None
        near_dist = None
        for other_id, other_sh in kept_hashes:
            dist = hamming(sh, other_sh)
            if dist <= config.SIMHASH_MAX_DIST:
                near_of = other_id
                near_dist = dist
                break
        if near_of is not None:
            report["near_duplicates"].append({"page_id": pid, "duplicate_of": near_of, "hamming": near_dist})
            continue

        page_copy = dict(page)
        page_copy["checksum"] = csum
        page_copy["simhash64"] = hex(sh)
        kept.append(page_copy)
        seen_checksums[csum] = pid
        kept_hashes.append((pid, sh))

    report["kept_pages"] = len(kept)
    report["exact_duplicate_count"] = len(report["exact_duplicates"])
    report["near_duplicate_count"] = len(report["near_duplicates"])

    config.DEDUP_REPORT_JSON.parent.mkdir(parents=True, exist_ok=True)
    config.DEDUP_REPORT_JSON.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return kept, report
