"""Application services shared by the CLI and the HTTP API.

These modules own stateful concerns (document registry, ingestion jobs and
pipeline rebuilds) so `src/api/server.py` stays thin.
"""
