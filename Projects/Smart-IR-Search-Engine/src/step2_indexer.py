import json
import math
import os
import re

STOP_WORDS = {
    "a", "about", "above", "after", "again", "against", "all", "am", "an", "and",
    "any", "are", "aren't", "as", "at", "be", "because", "been", "before", "being",
    "below", "between", "both", "but", "by", "can't", "cannot", "could", "couldn't",
    "did", "didn't", "do", "does", "doesn't", "doing", "don't", "down", "during",
    "each", "few", "for", "from", "further", "had", "hadn't", "has", "hasn't",
    "have", "haven't", "having", "he", "her", "here", "hers", "herself", "him",
    "himself", "his", "how", "i", "if", "in", "into", "is", "isn't", "it", "it's",
    "its", "itself", "me", "more", "most", "mustn't", "my", "myself", "no", "nor",
    "not", "of", "off", "on", "once", "only", "or", "other", "our", "ours",
    "ourselves", "out", "over", "own", "same", "she", "should", "shouldn't", "so",
    "some", "such", "than", "that", "the", "their", "theirs", "them", "themselves",
    "then", "there", "these", "they", "this", "those", "through", "to", "too",
    "under", "until", "up", "very", "was", "wasn't", "we", "were", "weren't",
    "what", "when", "where", "which", "while", "who", "whom", "why", "with",
    "won't", "would", "wouldn't", "you", "your", "yours", "yourself", "yourselves",
}


def porter_stem(word: str) -> str:
    """Porter-like stemmer لتوحيد جذور الكلمات بسهولة ووضوح."""
    if len(word) <= 3:
        return word
    if word.endswith("ies") and len(word) > 4:
        return word[:-3] + "y"
    if word.endswith("ing") and len(word) > 5:
        stem = word[:-3]
        if len(stem) >= 2 and stem[-1] == stem[-2]:
            stem = stem[:-1]
        return stem
    if word.endswith("ed") and len(word) > 4:
        stem = word[:-2]
        if len(stem) >= 2 and stem[-1] == stem[-2]:
            stem = stem[:-1]
        return stem
    if word.endswith("s") and not word.endswith("ss") and len(word) > 3:
        return word[:-1]
    return word


def preprocess_text(text: str) -> list[str]:
    tokens = re.findall(r"[a-z0-9]+", text.lower())
    return [porter_stem(t) for t in tokens if t not in STOP_WORDS and len(t) > 1]


def build_index(doc_file: str = "documents.json", out_file: str = "index_data.json") -> None:
    if not os.path.exists(doc_file):
        print("ملف documents.json غير موجود. شغّل step1_crawler.py أولاً.")
        return

    with open(doc_file, "r", encoding="utf-8") as f:
        documents = json.load(f)

    n_docs = len(documents)
    # term -> {str(doc_id): tf}
    inverted_index: dict[str, dict[str, int]] = {}
    doc_terms_map: dict[str, list[str]] = {}

    for doc in documents:
        doc_key = str(doc["doc_id"])
        combined_text = f"{doc['title']} {doc['title']} {doc['content']}"
        terms = preprocess_text(combined_text)
        doc_terms_map[doc_key] = terms

        tf_counts: dict[str, int] = {}
        for term in terms:
            tf_counts[term] = tf_counts.get(term, 0) + 1

        for term, tf in tf_counts.items():
            if term not in inverted_index:
                inverted_index[term] = {}
            inverted_index[term][doc_key] = tf

    # حساب IDF لكل كلمة: log10(N / df)
    idf: dict[str, float] = {}
    for term, postings in inverted_index.items():
        df = len(postings)
        idf[term] = math.log10(n_docs / df) if df > 0 else 0.0

    # تمثيل كل مستند كمتجه TF-IDF بالمعادلة:
    # w = (1 + log10(tf)) * log10(N / df)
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

    payload = {
        "num_docs": n_docs,
        "inverted_index": inverted_index,
        "idf": idf,
        "doc_vectors": doc_vectors,
        "doc_norms": doc_norms,
    }

    with open(out_file, "w", encoding="utf-8") as out:
        json.dump(payload, out, indent=2)

    print(f"[Step 2 Done] Indexed {n_docs} documents and {len(inverted_index)} unique stemmed terms.")
    print(f"Saved index and TF-IDF vectors to: {out_file}")


if __name__ == "__main__":
    build_index()
