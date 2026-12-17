"""Stop words. Owner: Mohammed Ashraf.

Study before coding:
  - section_assignment01_tokenization.ipynb — Section Assignment 01.
  - Section2.ipynb — Section 02 (20-30% of tokens removed).
Measure the removed fraction on our corpus, not on the BBC dataset.
"""

from __future__ import annotations

from .core.stopwords import get_stopwords, remove_stopwords, stopword_stats

__all__ = ["get_stopwords", "remove_stopwords", "stopword_stats"]
