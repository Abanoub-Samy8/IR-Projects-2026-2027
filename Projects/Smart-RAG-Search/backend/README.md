# Backend — Smart RAG Search API

Python/FastAPI backend for the Smart RAG Search project.

The project-level README is at `../README.md`. This file contains backend-specific notes.

## Quick start

```bash
cd backend
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\Activate.ps1
pip install -r requirements.txt
python app.py crawl --seed https://example.com/docs/ --max-pages 20 --max-depth 2
python app.py build
python app.py serve --host 127.0.0.1 --port 8000
```

The API listens on port `8000` by default. Use `--host 0.0.0.0` to allow other devices on the same LAN.

## Source map

```text
app.py                         CLI: crawl | build | ask | eval | serve
src/api/                       FastAPI server and telemetry
src/crawling/                  crawler, URL normalization, robots, extract, dedup
src/preprocessing/             analyzer and chunking
src/indexing/                  TF-IDF inverted index build/persist
src/retrieval/                 cosine search, semantic search, hybrid RRF fusion
src/rag/                       grounded prompt, local LLM client, answer orchestration
src/eval/                      dashboard metrics
src/services/                  document registry, jobs, shared pipeline
src/utils/config.py            paths, constants, model settings, API settings
docs/frontend_integration.md   Flutter/backend JSON contract
tests/                         ranking, TF-IDF and search-mode tests
data/                          empty generated-data placeholders
```

## Search modes

`RETRIEVAL_MODE` in `src/utils/config.py` sets the default (`hybrid`, `tfidf` or `semantic`). Callers can override it per request.

CLI:

```bash
python app.py ask "How does a polite crawler behave?" --mode tfidf
python app.py ask "How does a polite crawler behave?" --mode semantic
python app.py ask "How does a polite crawler behave?" --mode hybrid
```

HTTP:

```json
{"question": "How does a polite crawler behave?", "mode": "hybrid"}
```

Invalid `mode` values receive HTTP 422. Omitting `mode` uses the configured default.

## API

| Method | Path | Purpose |
|---|---|---|
| `GET` | `/health` | Readiness |
| `POST` | `/ask` | Grounded answer with sources; optional `mode` |
| `GET` | `/documents` | Document list and corpus counts |
| `POST` | `/ingest` | Start URL ingestion job |
| `GET` | `/ingest/{job_id}` | Poll ingestion progress |
| `DELETE` | `/documents/{id}` | Delete a document and rebuild the index |
| `GET` | `/evaluation` | Dashboard metrics |
| `GET` | `/models` | Local model probe |

## Local LLM

The answer stage uses a local GGUF model through `llama-cpp-python`.

- Model: **Qwen2.5 1.5B Instruct (Q4_K_M, GGUF)**
- Direct download: <https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf>
- Model page: <https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF>

Place the file here:

```text
data/models/qwen2.5-1.5b-instruct-q4_k_m.gguf
```

You can change the path with `LLM_MODEL_PATH` in `src/utils/config.py`. Model weights are not included and must not be committed.

## Tests

```bash
python -m unittest discover -s tests -p 'test_*.py'
```

## Data policy

`data/` contains only `.gitkeep` placeholders and `README.md`. Crawled pages, cleaned text, persisted indexes, jobs, ChromaDB files, logs, telemetry, and model weights are generated locally and should stay untracked.
