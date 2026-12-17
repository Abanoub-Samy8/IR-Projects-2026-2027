# Frontend integration contract (Flutter)

The RAG system uses a **local LLM through a Python library** (`llama-cpp-python` + a GGUF model file). The LLM is a
project choice, not a CS418 course topic — the graded material remains crawling,
conversion, dedup, preprocessing, indexing, retrieval and grounded answer assembly.

## Shape

```text
Flutter app (Ask / Corpus / Evaluation)
        → Python FastAPI backend (src/api/server.py)
        → document registry + inverted index + local LLM (GGUF)
```

Default backend base URL: `http://127.0.0.1:8000`.

- Android emulator: `http://10.0.2.2:8000`.
- Physical Android device over USB: `adb reverse tcp:8000 tcp:8000`, keep `http://127.0.0.1:8000`.
- Physical Android device over Wi-Fi: `http://<PC-LAN-IP>:8000`, run the backend with `--host 0.0.0.0` and allow inbound TCP 8000.

The Flutter client has three tabs: **Ask**, **Corpus**, **Evaluation**. Every tab
uses the same configurable base URL from the app's settings.

## Endpoints

### POST /ask

Request:

```json
{"question": "How does a polite crawler behave?", "mode": "hybrid"}
```

`mode` is optional. Accepted values:

- `"hybrid"` — TF-IDF cosine + ChromaDB semantic search, fused with RRF (default).
- `"tfidf"` — keyword/TF-IDF cosine only.
- `"semantic"` — dense vector search only; falls back to TF-IDF if the vector store is unavailable.

When `mode` is omitted, the backend uses `RETRIEVAL_MODE` from `src/utils/config.py`.

Success (HTTP 200):

```json
{
  "answer": "A polite crawler reads robots.txt and waits between requests.",
  "sources": [
    {
      "url": "https://example.com/crawling",
      "title": "Crawling basics",
      "section": "Politeness",
      "chunk_id": "d1a2b3-c001",
      "score": 0.81
    }
  ]
}
```

Refusal (HTTP 200, exact string):

```json
{"answer": "not found in the corpus", "sources": []}
```

Every `/ask` call is recorded (anonymously) for the Evaluation dashboard.

### GET /health

Healthy: `{"status":"ok"}` (HTTP 200).
Unhealthy: HTTP 503 with `{"detail":"index missing: ...; model missing: ..."}`.

The Corpus and Evaluation tabs work even when the GGUF model is missing; only
real answers require the model.

### GET /documents

```json
{
  "documents": [
    {
      "id": "d1a2b3c4e5f6",
      "page_id": "dd1a2b3c4e5f6",
      "url": "https://docs.python.org/3/tutorial/",
      "title": "The Python Tutorial",
      "chunk_count": 10,
      "word_count": 1800,
      "size_bytes": 24000,
      "created_at": "2026-11-27T00:00:00Z",
      "updated_at": "2026-11-27T00:01:00Z",
      "status": "ready",
      "error": null
    }
  ],
  "counts": {
    "documents": 1,
    "chunks": 10,
    "words": 1800,
    "ready_documents": 1
  }
}
```

### POST /ingest

Starts a background job: crawl one URL → extract readable text → dedup →
preprocess/chunk → rebuild the TF-IDF index.

Request:

```json
{"url": "https://docs.python.org/3/tutorial/"}
```

Response (HTTP 202):

```json
{
  "job_id": "9f3c1a2b4d5e",
  "url": "https://docs.python.org/3/tutorial/",
  "status": "queued",
  "stage": "queued",
  "progress": 0.0,
  "message": "Queued",
  "document_id": null,
  "error": null
}
```

### GET /ingest/{job_id}

```json
{
  "job_id": "9f3c1a2b4d5e",
  "url": "https://docs.python.org/3/tutorial/",
  "status": "running",
  "stage": "indexing",
  "progress": 0.82,
  "message": "Building the search index",
  "document_id": null,
  "error": null
}
```

Terminal states are `status: "completed"` (with `document_id`) or
`status: "failed"` (with a human-readable `error`). Stages are `queued`,
`crawling`, `extracting`, `preprocessing`, `indexing`, `completed`, `failed`.

### DELETE /documents/{id}

Removes the raw/clean files and manifest entry, then rebuilds the index.

Response (HTTP 200):

```json
{
  "deleted_id": "d1a2b3c4e5f6",
  "chunks_removed": 10,
  "pages_remaining": 0,
  "chunks_rebuilt": 0,
  "index_path": "/.../data/index/index.json"
}
```

Unknown id → HTTP 404.

### GET /evaluation

Alias: `GET /metrics`.

```json
{
  "generated_at": "2026-11-27T02:15:03Z",
  "corpus": {
    "documents": 1,
    "chunks": 10,
    "words": 1800,
    "index_ready": true,
    "model_ready": true
  },
  "retrieval": {
    "queries": 3,
    "hit_at_1": 1.0,
    "hit_at_k": 1.0,
    "mrr": 1.0,
    "ndcg_at_k": 1.0,
    "mean_top_score": 0.71,
    "mean_latency_ms": 1.2
  },
  "answers": {
    "total": 4,
    "answered": 3,
    "refusals": 1,
    "refusal_rate": 0.25,
    "average_sources": 3.0,
    "average_top_score": 0.68,
    "average_latency_ms": 910.5
  },
  "quality": {
    "coverage": 1.0,
    "average_chunks_per_document": 10.0,
    "orphan_chunks": 0,
    "index_freshness": "fresh"
  },
  "documents": [
    {"title": "The Python Tutorial", "chunks": 10, "words": 1800}
  ]
}
```

Retrieval metrics are generated from the live index using document titles and
section headings as queries; a hit means the top-ranked chunks belong to the
same document. Answer metrics are aggregated from anonymous `/ask` telemetry
(question hash only, never raw question text).

## Rules / contract details

1. Key names are case-sensitive. Invalid `mode` values receive HTTP 422.
2. `score`, `progress` and all metric values are JSON numbers.
3. Refusal answer is exactly `not found in the corpus` (case-insensitively matched by the client).
4. No invented sources/citations. Backend returns sources only for grounded answers.
5. Local GGUF model file is loaded from `data/models/` or `LLM_MODEL_PATH`; do not commit weights.
6. CORS is enabled for localhost/127.0.0.1 dev origins (Flutter web).
7. Only one ingestion/deletion runs at a time; both rebuild the whole index.

## Run

```bash
python app.py build
python app.py ask "How does a polite crawler behave?"
python app.py eval
python app.py serve --host 127.0.0.1 --port 8000
# or
python -m uvicorn src.api.server:app --host 127.0.0.1 --port 8000
```
