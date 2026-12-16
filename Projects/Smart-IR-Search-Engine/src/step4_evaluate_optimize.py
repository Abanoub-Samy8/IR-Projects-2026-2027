import json
import math
import os
import re
from step2_indexer import STOP_WORDS, porter_stem


def tokenize_with_config(
    text: str, use_stopwords: bool = True, use_stemming: bool = True
) -> list[str]:
    tokens = re.findall(r"[a-z0-9]+", text.lower())
    filtered = []
    for t in tokens:
        if len(t) <= 1:
            continue
        if use_stopwords and t in STOP_WORDS:
            continue
        if use_stemming:
            t = porter_stem(t)
        filtered.append(t)
    return filtered


def build_temp_index(
    documents: list[dict],
    use_stopwords: bool = True,
    use_stemming: bool = True,
    title_weight: int = 2,
) -> tuple[dict[str, float], dict[str, dict[str, float]], dict[str, float]]:
    n_docs = len(documents)
    inverted_index: dict[str, dict[str, int]] = {}
    doc_terms_map: dict[str, list[str]] = {}

    for doc in documents:
        doc_key = str(doc["doc_id"])
        title_part = " ".join([doc["title"]] * title_weight) if title_weight > 1 else doc["title"]
        combined = f"{title_part} {doc['content']}"
        terms = tokenize_with_config(
            combined, use_stopwords=use_stopwords, use_stemming=use_stemming
        )
        doc_terms_map[doc_key] = terms

        tf_counts: dict[str, int] = {}
        for term in terms:
            tf_counts[term] = tf_counts.get(term, 0) + 1

        for term, tf in tf_counts.items():
            if term not in inverted_index:
                inverted_index[term] = {}
            inverted_index[term][doc_key] = tf

    idf: dict[str, float] = {}
    for term, postings in inverted_index.items():
        df = len(postings)
        idf[term] = math.log10(n_docs / df) if df > 0 else 0.0

    doc_vectors: dict[str, dict[str, float]] = {}
    doc_norms: dict[str, float] = {}
    for doc in documents:
        doc_key = str(doc["doc_id"])
        terms = doc_terms_map[doc_key]
        tf_counts: dict[str, int] = {}
        for term in terms:
            tf_counts[term] = tf_counts.get(term, 0) + 1

        vec: dict[str, float] = {}
        norm_sq = 0.0
        for term, tf in tf_counts.items():
            wf = (1.0 + math.log10(tf)) * idf.get(term, 0.0)
            vec[term] = wf
            norm_sq += wf * wf
        doc_vectors[doc_key] = vec
        doc_norms[doc_key] = math.sqrt(norm_sq)

    return idf, doc_vectors, doc_norms


def rank_for_eval(
    query: str,
    idf: dict[str, float],
    doc_vectors: dict[str, dict[str, float]],
    doc_norms: dict[str, float],
    use_stopwords: bool = True,
    use_stemming: bool = True,
    top_k: int = 10,
) -> list[int]:
    q_terms = tokenize_with_config(
        query, use_stopwords=use_stopwords, use_stemming=use_stemming
    )
    if not q_terms:
        return []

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

    scored: list[tuple[int, float]] = []
    for doc_id_str, d_vec in doc_vectors.items():
        dot = sum(qw * d_vec.get(term, 0.0) for term, qw in q_vec.items())
        d_norm = doc_norms.get(doc_id_str, 0.0)
        if dot > 0.0 and d_norm > 0.0:
            scored.append((int(doc_id_str), dot / (q_norm * d_norm)))

    scored.sort(key=lambda x: x[1], reverse=True)
    return [doc_id for doc_id, _ in scored[:top_k]]


def evaluate_queries(
    documents: list[dict],
    test_queries: list[dict],
    use_stopwords: bool,
    use_stemming: bool,
    title_weight: int,
    k: int = 5,
) -> dict:
    idf, doc_vectors, doc_norms = build_temp_index(
        documents,
        use_stopwords=use_stopwords,
        use_stemming=use_stemming,
        title_weight=title_weight,
    )

    precisions, recalls, p_at_k_list, aps, rrs = [], [], [], [], []
    per_query_rows = []

    for item in test_queries:
        q = item["query"]
        relevant_set = set(item["relevant_ids"])
        retrieved = rank_for_eval(
            q,
            idf,
            doc_vectors,
            doc_norms,
            use_stopwords=use_stopwords,
            use_stemming=use_stemming,
            top_k=10,
        )
        retrieved_set = set(retrieved)

        tp = len(retrieved_set & relevant_set)
        precision = tp / len(retrieved) if retrieved else 0.0
        recall = tp / len(relevant_set) if relevant_set else 0.0

        top_k_ret = retrieved[:k]
        p_at_k = sum(1 for d in top_k_ret if d in relevant_set) / k

        # Average Precision (AP)
        hits = 0
        sum_prec = 0.0
        for idx, doc_id in enumerate(retrieved, start=1):
            if doc_id in relevant_set:
                hits += 1
                sum_prec += hits / idx
        ap = (sum_prec / len(relevant_set)) if relevant_set else 0.0

        # Reciprocal Rank (RR)
        rr = 0.0
        for idx, doc_id in enumerate(retrieved, start=1):
            if doc_id in relevant_set:
                rr = 1.0 / idx
                break

        precisions.append(precision)
        recalls.append(recall)
        p_at_k_list.append(p_at_k)
        aps.append(ap)
        rrs.append(rr)

        per_query_rows.append(
            {
                "query": q,
                "precision": round(precision, 4),
                "recall": round(recall, 4),
                f"p@{k}": round(p_at_k, 4),
                "ap": round(ap, 4),
                "rr": round(rr, 4),
            }
        )

    n_q = len(test_queries)
    return {
        "avg_precision": round(sum(precisions) / n_q, 4),
        "avg_recall": round(sum(recalls) / n_q, 4),
        f"avg_p@{k}": round(sum(p_at_k_list) / n_q, 4),
        "map": round(sum(aps) / n_q, 4),
        "mrr": round(sum(rrs) / n_q, 4),
        "per_query": per_query_rows,
    }


def main() -> None:
    if not os.path.exists("documents.json"):
        print("ملف documents.json غير موجود. شغّل step1_crawler.py أولاً.")
        return

    with open("documents.json", "r", encoding="utf-8") as f:
        documents = json.load(f)

    # بناء 10 استعلامات اختبارية بناءً على المواضيع الـ 11 في المجموعة
    topic_queries = [
        ("information retrieval indexing models", "Information Retrieval Basics"),
        ("inverted index posting list term frequency", "Inverted Index Data Structure"),
        ("tf idf weight document frequency", "TF-IDF Weighting Scheme"),
        ("cosine similarity query vector space", "Cosine Similarity Ranking"),
        ("bm25 probabilistic length normalization", "BM25 Probabilistic Model"),
        ("web crawler breadth first search links", "Web Crawling Architecture"),
        ("tokenization stop words stemming preprocessing", "Text Preprocessing Pipeline"),
        ("precision recall map mrr evaluation", "Evaluation Metrics MAP and MRR"),
        ("pagerank authority links web pages", "PageRank Link Analysis"),
        ("semantic search embeddings vector similarity", "Vector Databases and Semantic Search"),
    ]

    test_queries = []
    for q_text, topic_prefix in topic_queries:
        rel_ids = [d["doc_id"] for d in documents if d["title"].startswith(topic_prefix)]
        test_queries.append({"query": q_text, "relevant_ids": rel_ids})

    settings = [
        {
            "name": "Setting 1: Raw Tokens (No Stopwords, No Stemming, Title x1)",
            "use_stopwords": False,
            "use_stemming": False,
            "title_weight": 1,
        },
        {
            "name": "Setting 2: Stopwords + Stemming (Title x1)",
            "use_stopwords": True,
            "use_stemming": True,
            "title_weight": 1,
        },
        {
            "name": "Setting 3: Stopwords + Stemming + Title Boost (Title x2)",
            "use_stopwords": True,
            "use_stemming": True,
            "title_weight": 2,
        },
    ]

    comparison_results = []
    print("=== Evaluation Across 10 Test Queries & 3 Engine Settings ===\n")
    for cfg in settings:
        metrics = evaluate_queries(
            documents,
            test_queries,
            use_stopwords=cfg["use_stopwords"],
            use_stemming=cfg["use_stemming"],
            title_weight=cfg["title_weight"],
            k=5,
        )
        entry = {"setting": cfg["name"], **metrics}
        comparison_results.append(entry)
        print(
            f"{cfg['name']}\n"
            f"   Precision: {metrics['avg_precision']} | Recall: {metrics['avg_recall']} | "
            f"P@5: {metrics['avg_p@5']} | MAP: {metrics['map']} | MRR: {metrics['mrr']}\n"
        )

    best_setting = max(comparison_results, key=lambda x: (x["map"], x["mrr"], x["avg_p@5"]))
    print(f"Best Setting Selected: {best_setting['setting']} (MAP={best_setting['map']}, MRR={best_setting['mrr']})")

    with open("evaluation_report.json", "w", encoding="utf-8") as out:
        json.dump(
            {"best_setting": best_setting["setting"], "comparisons": comparison_results},
            out,
            indent=2,
            ensure_ascii=False,
        )
    print("Saved evaluation report to: evaluation_report.json")


if __name__ == "__main__":
    main()
