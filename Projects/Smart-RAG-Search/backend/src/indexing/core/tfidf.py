"""TF-IDF and cosine similarity helpers.

Course refs:
- Section2.ipynb mentions TF-IDF weighting conceptually.
- Section5.ipynb covers crawl -> documents -> tokens -> stems.
- Section6&7.ipynb covers TF, IDF, TF-IDF, query TF-IDF and cosine ranking.

Formula note: the course uses raw TF (count / length) and log(N / df). The
project uses sublinear TF (1 + log(count)) and smoothed IDF
(log((N + 1) / (df + 1)) + 1). This avoids zero weights and reduces long-chunk
bias while keeping the same TF-IDF + cosine idea.
"""

from __future__ import annotations

import math
from collections import Counter


def build_tfidf(docs_tokens: list[list[str]]) -> tuple[dict[str, dict[int, float]], dict[str, float], list[float]]:
    """Build sparse TF-IDF vectors.

    Returns:
        tfidf_index: term -> {doc_id: weight}
        idf: term -> idf weight
        doc_norms: euclidean norm per doc_id
    """
    n_docs = len(docs_tokens)
    df: Counter[str] = Counter()
    tfs: list[Counter[str]] = []
    for tokens in docs_tokens:
        tf = Counter(tokens)
        tfs.append(tf)
        df.update(tf.keys())

    idf = {term: math.log((n_docs + 1) / (freq + 1)) + 1.0 for term, freq in df.items()}

    tfidf_index: dict[str, dict[int, float]] = {}
    doc_norms = [0.0] * n_docs
    for doc_id, tf in enumerate(tfs):
        norm_sq = 0.0
        for term, count in tf.items():
            weight = (1.0 + math.log(count)) * idf.get(term, 0.0)
            if weight <= 0:
                continue
            tfidf_index.setdefault(term, {})[doc_id] = weight
            norm_sq += weight * weight
        doc_norms[doc_id] = math.sqrt(norm_sq)
    return tfidf_index, idf, doc_norms


def vectorize_query(tokens: list[str], idf: dict[str, float]) -> tuple[dict[str, float], float]:
    tf = Counter(tokens)
    vec: dict[str, float] = {}
    norm_sq = 0.0
    for term, count in tf.items():
        if term not in idf:
            continue
        weight = (1.0 + math.log(count)) * idf[term]
        vec[term] = weight
        norm_sq += weight * weight
    return vec, math.sqrt(norm_sq)
