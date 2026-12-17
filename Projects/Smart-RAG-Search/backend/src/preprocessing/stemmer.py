"""Stemming. Owner: Mohammed Ashraf.

Study before coding:
  - Section3.ipynb — Section 03 (Porter / Snowball / Lancaster).
  - assignment2.ipynb — Assignment 2 (why Snowball beats Lancaster here).
"""

from __future__ import annotations

from .core.stem import get_stemmer, stem

__all__ = ["get_stemmer", "stem"]
