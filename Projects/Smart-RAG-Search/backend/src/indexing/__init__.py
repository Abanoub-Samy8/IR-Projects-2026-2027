"""Indexing package.

Public API:
- build_index(chunks, index_path=None)
"""

from .build_index import build_index

__all__ = ["build_index"]
