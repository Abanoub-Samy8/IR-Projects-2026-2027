"""Tokenization unit.

Course refs:
- code/sections/Section2.ipynb
- code/sections/Section4.ipynb (formTokens idea)
- code/assignments/section_assignment01_tokenization.ipynb
"""

from __future__ import annotations

import re

try:
    import nltk
    from nltk.tokenize import word_tokenize as _nltk_word_tokenize
except Exception:  # pragma: no cover - optional dependency fallback
    nltk = None
    _nltk_word_tokenize = None

_WORD_RE = re.compile(r"[A-Za-z0-9]+(?:'[A-Za-z0-9]+)?")


def _ensure_nltk_punkt() -> bool:
    if nltk is None or _nltk_word_tokenize is None:
        return False
    try:
        nltk.data.find("tokenizers/punkt")
    except LookupError:
        try:
            nltk.download("punkt", quiet=True)
        except Exception:
            return False
    except Exception:
        return False
    return True


def tokenize(text: str) -> list[str]:
    """Split text into tokens.

    Uses NLTK word_tokenize when available; falls back to a simple regex.
    Punctuation-only tokens are removed.
    """
    if not text:
        return []

    if _ensure_nltk_punkt():
        try:
            raw = _nltk_word_tokenize(text)
        except Exception:
            raw = _WORD_RE.findall(text)
    else:
        raw = _WORD_RE.findall(text)

    tokens: list[str] = []
    for token in raw:
        token = token.strip()
        if not token:
            continue
        # Keep words/numbers; drop punctuation-only tokens like "." or "?".
        if any(ch.isalnum() for ch in token):
            tokens.append(token)
    return tokens
