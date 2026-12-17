"""Dense semantic retrieval backed by a persistent ChromaDB collection.

The lexical TF-IDF index in ``data/index/index.json`` stays the course
baseline (Sections 6&7). This module owns the vector side of hybrid retrieval:
it embeds the same chunks into ``data/chroma`` and answers nearest-neighbour
queries. ``retrieval.core.rank.hybrid_search`` fuses both result lists.

ChromaDB's default embedding function (all-MiniLM-L6-v2 via ONNX) is used, so
no PyTorch install is required and the model runs on CPU.
"""

from __future__ import annotations

import logging
from typing import Any

from src.utils import config

logger = logging.getLogger(__name__)

_BATCH_SIZE = 256
_client: Any = None


def available() -> bool:
    """True when the chromadb package can be imported."""
    try:
        import chromadb  # noqa: F401
    except Exception:
        return False
    return True


def _client_instance() -> Any:
    global _client
    if _client is None:
        import chromadb

        config.CHROMA_DIR.mkdir(parents=True, exist_ok=True)
        _client = chromadb.PersistentClient(path=str(config.CHROMA_DIR))
    return _client


def _get_collection(create: bool = False) -> Any:
    client = _client_instance()
    if create:
        return client.get_or_create_collection(
            name=config.CHROMA_COLLECTION,
            metadata={"hnsw:space": "cosine"},
        )
    try:
        return client.get_collection(config.CHROMA_COLLECTION)
    except Exception:
        return None


def count() -> int:
    """Number of embedded chunks currently stored, or 0 when unavailable."""
    try:
        collection = _get_collection(create=False)
        return int(collection.count()) if collection is not None else 0
    except Exception:
        return 0


def rebuild(chunks: list[dict[str, Any]]) -> int:
    """Replace the vector collection with ``chunks`` and return the count.

    The collection is deleted and recreated so a rebuild can never mix old and
    new chunks. Embeddings are computed by Chroma in batches at upload time.
    """
    client = _client_instance()
    try:
        client.delete_collection(config.CHROMA_COLLECTION)
    except Exception:
        pass

    collection = client.create_collection(
        name=config.CHROMA_COLLECTION,
        metadata={"hnsw:space": "cosine"},
    )

    ids: list[str] = []
    documents: list[str] = []
    metadatas: list[dict[str, str]] = []
    for chunk in chunks:
        text = str(chunk.get("text") or "").strip()
        chunk_id = str(chunk.get("chunk_id") or "").strip()
        if not text or not chunk_id:
            continue
        ids.append(chunk_id)
        documents.append(text)
        metadatas.append(
            {
                "page_id": str(chunk.get("page_id") or ""),
                "url": str(chunk.get("url") or ""),
                "title": str(chunk.get("title") or ""),
                "section": str(chunk.get("section") or ""),
            }
        )

    for start in range(0, len(ids), _BATCH_SIZE):
        stop = start + _BATCH_SIZE
        collection.add(
            ids=ids[start:stop],
            documents=documents[start:stop],
            metadatas=metadatas[start:stop],
        )

    logger.info("Embedded %s chunks into %s", len(ids), config.CHROMA_DIR)
    return len(ids)


def query(question: str, k: int = 10) -> list[dict[str, Any]]:
    """Return the ``k`` most semantically similar chunks.

    ``score`` is the cosine similarity (``1 - distance`` with the collection's
    cosine space) so it is comparable with the TF-IDF cosine scores.
    """
    question = (question or "").strip()
    if not question:
        return []

    collection = _get_collection(create=False)
    if collection is None:
        return []
    total = int(collection.count())
    if total == 0:
        return []

    limit = max(1, min(int(k), total))
    result = collection.query(query_texts=[question], n_results=limit)

    ids = (result.get("ids") or [[]])[0]
    documents = (result.get("documents") or [[]])[0]
    metadatas = (result.get("metadatas") or [[]])[0]
    distances = (result.get("distances") or [[]])[0]

    items: list[dict[str, Any]] = []
    for index, chunk_id in enumerate(ids):
        metadata = metadatas[index] if index < len(metadatas) and metadatas[index] else {}
        distance = float(distances[index]) if index < len(distances) else 1.0
        items.append(
            {
                "chunk_id": chunk_id,
                "page_id": metadata.get("page_id"),
                "url": metadata.get("url"),
                "title": metadata.get("title"),
                "section": metadata.get("section"),
                "text": documents[index] if index < len(documents) else "",
                "score": max(0.0, min(1.0, 1.0 - distance)),
            }
        )
    return items
