"""Regression tests for the retrieval ranking heuristics."""

import unittest

from src.retrieval.core.rank import _is_definitional, _relevance_boost


class RankingHeuristicsTests(unittest.TestCase):
    def test_definitional_queries_are_detected(self):
        self.assertTrue(_is_definitional("What is cancer"))
        self.assertTrue(_is_definitional("Define cancer"))
        self.assertFalse(_is_definitional("Cancer treatments in Japan"))

    def test_lead_chunk_outweighs_reference_noise(self):
        lead = {
            "chunk_id": "doc-c001",
            "title": "Cancer - Wikipedia",
            "section": "Cancer - Wikipedia",
            "text": "Cancer is a group of diseases involving uncontrolled cell growth.",
        }
        noise = {
            "chunk_id": "doc-c095",
            "title": "Cancer - Wikipedia",
            "section": "See also",
            "text": "- Cancer screening - Cancer treatment - Causes of cancer",
        }
        lead_boost = _relevance_boost(lead, ["cancer"], definitional=True)
        noise_boost = _relevance_boost(noise, ["cancer"], definitional=True)
        self.assertGreater(lead_boost, noise_boost)


if __name__ == "__main__":
    unittest.main()
