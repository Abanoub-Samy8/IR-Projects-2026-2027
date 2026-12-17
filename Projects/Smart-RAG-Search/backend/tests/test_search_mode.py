"""Tests for per-request search-mode selection."""

from __future__ import annotations

import unittest
from unittest.mock import patch

from pydantic import ValidationError

from src.api import server
from src.rag import answer as answer_module
from src.utils import config


class SearchModeTests(unittest.TestCase):
    def test_answer_forwards_explicit_mode_to_retrieval(self):
        with patch.object(answer_module, "search", return_value=[]) as search_mock:
            result = answer_module.answer("How does crawling work?", mode="tfidf")

        search_mock.assert_called_once_with(
            "How does crawling work?",
            k=config.ANSWER_TOP_K,
            mode="tfidf",
        )
        self.assertEqual(result["sources"], [])

    def test_ask_endpoint_forwards_mode_and_trims_question(self):
        payload = {"answer": "Grounded answer.", "sources": []}
        with (
            patch.object(server, "answer", return_value=payload) as answer_mock,
            patch.object(server, "record_ask_event"),
        ):
            result = server.ask(
                server.AskRequest(question="  How does crawling work?  ", mode="semantic")
            )

        answer_mock.assert_called_once_with(
            "How does crawling work?",
            k=config.ANSWER_TOP_K,
            mode="semantic",
        )
        self.assertEqual(result, payload)

    def test_ask_request_rejects_unknown_mode(self):
        with self.assertRaises(ValidationError):
            server.AskRequest(question="Question", mode="unknown")


if __name__ == "__main__":
    unittest.main()
