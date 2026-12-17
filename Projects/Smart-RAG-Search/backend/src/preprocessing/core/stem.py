"""Stemming unit.

Course refs:
- Section3.ipynb (Porter/Snowball/Lancaster)
- Assignment 2: Snowball preferred over Lancaster over-stemming.
"""

from __future__ import annotations

try:
    from nltk.stem.snowball import SnowballStemmer
except Exception:  # pragma: no cover
    SnowballStemmer = None


_STEMMER = SnowballStemmer(language="english") if SnowballStemmer else None


def get_stemmer():
    return _STEMMER


def stem(tokens: list[str]) -> list[str]:
    if _STEMMER is None:
        return list(tokens)
    return [_STEMMER.stem(t) for t in tokens]
