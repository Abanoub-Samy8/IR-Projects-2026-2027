"""Crawler internal modules.

Split to avoid spaghetti code:
- fetch.py: HTTP fetch + retries + politeness
- parse.py: HTML cleaning and link extraction
- storage.py: save markdown/jsonl/report
- runner.py: BFS crawl orchestration
"""
