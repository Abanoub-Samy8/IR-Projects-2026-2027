"""Forward -> inverted index with TF-IDF. Owner: Bassant Yousry.

Study before coding:
  - Section5.ipynb - crawl -> documents -> tokens -> stems.
  - Section6&7.ipynb - TF-IDF scoring, query TF-IDF, cosine ranking.
  - Section2.ipynb - Section 02 (TF-IDF weights).
Use Mohammed's preprocess() in both the indexer and the searcher.
"""

from __future__ import annotations

from .core.build import build_index

__all__ = ["build_index"]
