# Data directories

Generated content is intentionally not included in the fork. These folders are placeholders so the app can recreate everything locally.

| Path | Holds |
|---|---|
| `raw/` | Crawled documents saved as `.md` |
| `clean/` | Converted, noise-removed text |
| `tokens/` | Preprocessed text, one file per page |
| `meta/` | `pages.jsonl`, crawl reports, dedup report, document registry |
| `index/` | Persisted TF-IDF index |
| `jobs/` | URL-ingestion job state |
| `models/` | Local GGUF model file — **do not commit** |
| `chroma/` | Persistent ChromaDB vector store |
| `eval/` | Evaluation metrics and anonymous telemetry |
| `logs/` | Local server logs |

Run `python app.py crawl ...` and `python app.py build` from the backend folder to populate the corpus and index.

Never commit model weights, raw pages from sites that forbid redistribution, API keys, or private data.
