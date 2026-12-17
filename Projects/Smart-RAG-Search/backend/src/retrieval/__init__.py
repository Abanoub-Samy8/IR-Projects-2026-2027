"""Retrieval package.

Public API:
- search(query, k=5, index_path=None, mode=None)
"""

from .search import search

__all__ = ["search"]
