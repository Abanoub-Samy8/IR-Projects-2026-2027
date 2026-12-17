"""TF-IDF cosine retrieval, top-k. Owner: Bassant Yousry.

Study before coding:
  - Section5.ipynb - crawl -> documents -> tokens -> stems.
  - Section6&7.ipynb - query TF-IDF, cosine similarity, document ranking.
  - Section2.ipynb - Section 02 (TF-IDF).
Query must pass through the same preprocess() used to build the index.
"""

from __future__ import annotations

from .core.rank import search

__all__ = ["search"]
