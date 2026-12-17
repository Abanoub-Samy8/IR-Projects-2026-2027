"""Section 6&7 regression tests: TF-IDF weights and cosine ranking."""

from __future__ import annotations

import os
import tempfile
import unittest

from src.indexing.core.tfidf import build_tfidf, vectorize_query


class TfidfSection67Tests(unittest.TestCase):
    def test_smoothed_idf_keeps_a_positive_weight_for_common_terms(self):
        # 'a' appears in every document. The course formula log(N/df) would
        # give 0; the project's smoothed IDF must stay positive.
        docs = [["a", "b"], ["a", "c"]]
        _, idf, _ = build_tfidf(docs)
        self.assertGreater(idf["a"], 0.0)
        self.assertGreater(idf["b"], idf["a"])

    def test_query_vector_reuses_document_idf(self):
        docs = [["information", "retrieval"], ["information", "course"]]
        _, idf, _ = build_tfidf(docs)
        vec, norm = vectorize_query(["information"], idf)
        self.assertAlmostEqual(vec["information"], idf["information"])
        self.assertAlmostEqual(norm, idf["information"])

    def test_unknown_query_term_is_ignored(self):
        docs = [["crawler", "link"]]
        _, idf, _ = build_tfidf(docs)
        vec, norm = vectorize_query(["database"], idf)
        self.assertEqual(vec, {})
        self.assertEqual(norm, 0.0)

    def test_cosine_ranks_the_matching_chunk_first(self):
        from src.indexing import build_index
        from src.retrieval import search

        chunks = [
            {
                "chunk_id": "c1",
                "page_id": "p1",
                "url": "u1",
                "title": "Information retrieval",
                "section": "Section6&7",
                "text": "Information retrieval ranks documents with TF-IDF and cosine similarity.",
            },
            {
                "chunk_id": "c2",
                "page_id": "p2",
                "url": "u2",
                "title": "Crawling",
                "section": "Section5",
                "text": "A crawler downloads pages and follows links.",
            },
        ]
        with tempfile.TemporaryDirectory() as tmp:
            index_path = os.path.join(tmp, "index.json")
            build_index(chunks, index_path=index_path)
            results = search("information retrieval", k=2, index_path=index_path)
        self.assertTrue(results)
        self.assertEqual(results[0]["chunk_id"], "c1")
        self.assertGreater(results[0]["score"], 0.0)


if __name__ == "__main__":
    unittest.main()
