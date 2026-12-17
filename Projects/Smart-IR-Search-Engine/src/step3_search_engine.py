import json
import math
import os
from step2_indexer import preprocess_text


def load_engine_data(
    docs_path: str = "documents.json", index_path: str = "index_data.json"
) -> tuple[dict[str, dict], dict]:
    if not os.path.exists(docs_path) or not os.path.exists(index_path):
        raise FileNotFoundError(
            "تأكد من وجود documents.json و index_data.json (شغّل step1 و step2 أولاً)."
        )

    with open(docs_path, "r", encoding="utf-8") as f:
        docs_list = json.load(f)
    docs_by_id = {str(d["doc_id"]): d for d in docs_list}

    with open(index_path, "r", encoding="utf-8") as f:
        index_data = json.load(f)

    return docs_by_id, index_data


def build_snippet(content: str, query_terms: list[str], max_len: int = 160) -> str:
    """استخراج مقتطف قصير واضح من نص المستند."""
    clean_content = " ".join(content.split())
    lower_content = clean_content.lower()

    for term in query_terms:
        idx = lower_content.find(term)
        if idx != -1:
            start = max(0, idx - 40)
            end = min(len(clean_content), start + max_len)
            snippet = clean_content[start:end]
            if start > 0:
                snippet = "..." + snippet
            if end < len(clean_content):
                snippet = snippet + "..."
            return snippet

    return clean_content[:max_len] + ("..." if len(clean_content) > max_len else "")


def search_cosine(
    query: str,
    docs_by_id: dict[str, dict],
    index_data: dict,
    top_k: int = 5,
) -> list[dict]:
    """الخطوات 5-8: معالجة الاستعلام، حساب Cosine Similarity، الترتيب، وإرجاع Top X."""
    q_terms = preprocess_text(query)
    if not q_terms:
        return []

    idf: dict[str, float] = index_data["idf"]
    doc_vectors: dict[str, dict[str, float]] = index_data["doc_vectors"]
    doc_norms: dict[str, float] = index_data["doc_norms"]

    # حساب TF للاستعلام وبناء متجه الاستعلام TF-IDF
    q_tf: dict[str, int] = {}
    for t in q_terms:
        q_tf[t] = q_tf.get(t, 0) + 1

    q_vec: dict[str, float] = {}
    q_norm_sq = 0.0
    for term, tf in q_tf.items():
        if term in idf:
            w = (1.0 + math.log10(tf)) * idf[term]
            q_vec[term] = w
            q_norm_sq += w * w

    q_norm = math.sqrt(q_norm_sq)
    if q_norm == 0.0:
        return []

    scored: list[tuple[str, float]] = []
    for doc_id, d_vec in doc_vectors.items():
        dot_product = sum(q_weight * d_vec.get(term, 0.0) for term, q_weight in q_vec.items())
        d_norm = doc_norms.get(doc_id, 0.0)
        if dot_product > 0.0 and d_norm > 0.0:
            sim = dot_product / (q_norm * d_norm)
            scored.append((doc_id, sim))

    # ترتيب تنازلي حسب درجة التشابه
    scored.sort(key=lambda x: x[1], reverse=True)

    results = []
    for rank, (doc_id, score) in enumerate(scored[:top_k], start=1):
        doc = docs_by_id[doc_id]
        results.append(
            {
                "rank": rank,
                "score": round(score, 6),
                "title": doc["title"],
                "url": doc["url"],
                "snippet": build_snippet(doc["content"], q_terms),
            }
        )
    return results


def search_bm25_bonus(
    query: str,
    docs_by_id: dict[str, dict],
    index_data: dict,
    top_k: int = 5,
    k1: float = 1.5,
    b: float = 0.75,
) -> list[dict]:
    """نموذج BM25 الإضافي (Bonus) كبديل للترتيب."""
    q_terms = preprocess_text(query)
    if not q_terms:
        return []

    inverted_index: dict[str, dict[str, int]] = index_data["inverted_index"]
    n_docs = index_data["num_docs"]
    doc_vectors: dict[str, dict[str, float]] = index_data["doc_vectors"]

    doc_lengths = {doc_id: sum(1 for _ in vec) for doc_id, vec in doc_vectors.items()}
    avg_dl = (sum(doc_lengths.values()) / len(doc_lengths)) if doc_lengths else 1.0

    scores: dict[str, float] = {}
    for term in set(q_terms):
        postings = inverted_index.get(term, {})
        df = len(postings)
        if df == 0:
            continue
        idf_bm25 = math.log((n_docs - df + 0.5) / (df + 0.5) + 1.0)
        for doc_id, tf in postings.items():
            dl = doc_lengths.get(doc_id, 1)
            denom = tf + k1 * (1.0 - b + b * (dl / avg_dl))
            term_score = idf_bm25 * ((tf * (k1 + 1.0)) / denom)
            scores[doc_id] = scores.get(doc_id, 0.0) + term_score

    ranked_ids = sorted(scores.items(), key=lambda x: x[1], reverse=True)[:top_k]
    results = []
    for rank, (doc_id, sc) in enumerate(ranked_ids, start=1):
        doc = docs_by_id[doc_id]
        results.append(
            {
                "rank": rank,
                "score": round(sc, 6),
                "title": doc["title"],
                "url": doc["url"],
                "snippet": build_snippet(doc["content"], q_terms),
            }
        )
    return results


if __name__ == "__main__":
    docs, idx_data = load_engine_data()
    sample_query = "inverted index tf idf cosine similarity"
    print(f"=== Top 5 Results (Cosine Similarity) for: '{sample_query}' ===")
    for item in search_cosine(sample_query, docs, idx_data, top_k=5):
        print(
            f"Rank #{item['rank']} | Score: {item['score']} | {item['title']}\n"
            f"   URL: {item['url']}\n"
            f"   Snippet: {item['snippet']}"
        )
