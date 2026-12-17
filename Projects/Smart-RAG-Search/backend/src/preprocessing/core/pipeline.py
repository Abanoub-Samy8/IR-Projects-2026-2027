"""Preprocessing pipeline orchestration.

Order is fixed (Lecture 03 / project contract):
tokenize -> lowercase/normalize -> stopwords -> stem
"""

from __future__ import annotations

from .normalize import normalize_case
from .stem import stem
from .stopwords import remove_stopwords
from .tokenize import tokenize


def preprocess(text: str) -> list[str]:
    tokens = tokenize(text)
    tokens = normalize_case(tokens)
    tokens = remove_stopwords(tokens)
    tokens = stem(tokens)
    return tokens
