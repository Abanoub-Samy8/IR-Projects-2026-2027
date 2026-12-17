# Smart RAG Search — Grounded Information Retrieval System

## 1. Project Title

**Smart RAG Search — Grounded Information Retrieval System**

A general-purpose Information Retrieval project that makes every retrieval stage visible:

```text
crawl → extract/clean → dedup → preprocess/chunk → index → retrieve → grounded local-LLM answer
```

---

## 2. Student Name(s)

1. Asser Mohammed Youssef
2. Sarah Mohammed Gomaa
3. Hazem Sherif Emam
4. Mohammed Ashraf Saeed
5. Steven Mounir Soliman
6. Rawan Alaa Mahmoud

---

## 3. Project Description

Smart RAG Search is a general web-corpus Retrieval-Augmented Generation system with a Flutter client. It collects allowed web pages, cleans and deduplicates them, converts them into searchable chunks, builds a TF-IDF inverted index, and ranks documents with cosine similarity. It also supports dense semantic retrieval with ChromaDB and can combine both approaches into a hybrid search result.

The user chooses the retrieval strategy for each question: **Hybrid** (TF-IDF + vectors), **Keyword** (TF-IDF only), or **Semantic** (vector similarity only). The frontend sends the selected mode in the `/ask` request, and the backend applies it per request.

The system then builds a grounded prompt from the retrieved chunks and asks a local language model to phrase an answer using only that evidence. If no relevant evidence is found, it refuses instead of inventing an answer.

The project demonstrates the course topics: crawling, text preprocessing, stemming/lemmatization concepts, inverted indexes, TF-IDF, cosine similarity, semantic search, vector databases, and retrieval evaluation. No single website or document collection is required; the corpus is whatever allowed pages are crawled or ingested into the index.

---

## 4. Technologies and Tools Used

### Backend

- **Python** — main backend language
- **FastAPI** and **Uvicorn** — HTTP API server
- **BeautifulSoup** — HTML parsing and content extraction
- **NLTK** — tokenization and stemming support
- **TF-IDF + cosine similarity** — lexical ranking and keyword search
- **SimHash64** — near-duplicate detection
- **ChromaDB** — persistent vector storage and semantic search
- **llama-cpp-python** — local GGUF model inference

### Frontend

- **Flutter / Dart** — cross-platform client
- **http** — API calls to the FastAPI backend
- **shared_preferences** — persisted backend URL, language and search mode
- **url_launcher** — opening source links
- **Android and Web** — supported targets

---

## 5. Main Features

### Backend features

- BFS web crawler with URL normalization, robots/politeness, retries, and crawl reports.
- Single-URL ingestion for adding pages from the Flutter app.
- Text extraction and boilerplate/noise removal.
- Exact dedup with SHA-256 and near-dedup with SimHash64.
- Preprocessing pipeline: tokenize → lowercase/normalize → stop words → stem.
- Overlapping chunking with metadata.
- TF-IDF inverted index persisted to disk.
- Per-request `hybrid`, `tfidf` or `semantic` retrieval with cosine top-k ranking.
- ChromaDB semantic retrieval and hybrid reciprocal-rank fusion.
- Grounded prompt construction and refusal logic.
- Local LLM answer generation with source chunks.
- Document registry, ingestion jobs, deletion, and index rebuilds.
- Retrieval metrics, answer telemetry, and corpus-health metrics.
- CLI commands: `crawl`, `build`, `ask`, `eval`, `serve`; `ask` accepts `--mode`.

### Frontend features

- **Ask** tab: grounded answers, source cards, scores, refusal/offline/error states.
- Search-mode selector for **Hybrid**, **Keyword (TF-IDF)** and **Semantic** retrieval; selection is saved on the device.
- **Corpus** tab: add a page by URL, watch live job progress, list documents, and remove documents.
- **Dataflow** tab: interactive visual explanation of chunking, tokenization, stop words, stemming/lemmatization, and TF-IDF/vector storage.
- **Evaluation** tab: retrieval quality, answer telemetry, corpus health, and content distribution.
- **Course Lectures & Sections** drawer: lecture-tagged documentation hub linked to app screens.
- Animated live RAG query dialog that reflects the selected search mode.
- Configurable and persisted backend base URL.
- Backend health badge with manual refresh.
- Responsive layout, light/dark theme, and Arabic/English UI strings.

---

## 6. How to Run the Project

### Repository structure used in the fork

```text
Projects/
└── Smart-RAG-Search/
    ├── README.md
    ├── screenshots/
    ├── backend/
    │   ├── app.py
    │   ├── requirements.txt
    │   ├── src/
    │   ├── docs/
    │   ├── scripts/
    │   ├── tests/
    │   └── data/
    └── frontend/
        ├── lib/
        ├── test/
        ├── android/
        ├── web/
        ├── pubspec.yaml
        └── pubspec.lock
```

Generated data, local model weights, crawled pages, vector-store files, `.venv`, and build artifacts are intentionally not included.

### A. Run the backend

From the project folder:

```bash
cd backend
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

Crawl an allowed seed URL and build the index:

```bash
python app.py crawl --seed https://example.com/docs/ --max-pages 20 --max-depth 2
python app.py build
```

Ask from the command line, optionally selecting a mode:

```bash
python app.py ask "How does a polite crawler behave?"
python app.py ask "How does a polite crawler behave?" --mode tfidf
python app.py ask "How does a polite crawler behave?" --mode semantic
python app.py ask "How does a polite crawler behave?" --mode hybrid
```

Run the API server. Pick the host that matches how the frontend connects:

| Use case | Start backend | Frontend base URL |
|---|---|---|
| Same PC / desktop browser | `python app.py serve --host 127.0.0.1 --port 8000` | `http://127.0.0.1:8000` |
| Android emulator | `python app.py serve --host 127.0.0.1 --port 8000` | `http://10.0.2.2:8000` |
| Physical phone over USB (ADB) | `python app.py serve --host 127.0.0.1 --port 8000` | `http://127.0.0.1:8000` after `adb reverse` |
| Physical phone/tablet over Wi-Fi | `python app.py serve --host 0.0.0.0 --port 8000` | `http://<PC-LAN-IP>:8000` |

USB / wired Android device (recommended for development):

```bash
adb reverse tcp:8000 tcp:8000
```

Keep the backend on `127.0.0.1` and the app URL on `http://127.0.0.1:8000`. Re-run the command after reconnecting the cable or rebooting.

Wi-Fi / LAN (phone and computer on the same network):

1. Find your computer LAN IP (Windows: `ipconfig`; Linux/macOS: `ip addr` or `ifconfig`).
2. Start the backend on all interfaces:

   ```bash
   python app.py serve --host 0.0.0.0 --port 8000
   ```

3. Make sure the firewall allows inbound TCP port 8000.
4. Test from the other device: `http://<PC-LAN-IP>:8000/health`.
5. In the app settings, set the backend URL to `http://<PC-LAN-IP>:8000`.

Windows Firewall examples (run as Administrator):

```powershell
New-NetFirewallRule -DisplayName "Smart RAG Search API 8000" -Direction Inbound -Protocol TCP -LocalPort 8000 -Action Allow -Profile Private,Public
```

```cmd
netsh advfirewall firewall add rule name="Smart RAG Search API 8000" dir=in action=allow protocol=TCP localport=8000 profile=private,public
```

If the phone is on mobile data, Wi-Fi isolation is enabled, or the firewall blocks the port, use the USB `adb reverse` option instead.

### B. Add the local LLM model

The answer stage needs a local GGUF model.

- Model: **Qwen2.5 1.5B Instruct (Q4_K_M, GGUF)**
- Direct download: <https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf>
- Model page: <https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF>

Download the `.gguf` file and place it here:

```text
backend/data/models/qwen2.5-1.5b-instruct-q4_k_m.gguf
```

The path can be changed through `LLM_MODEL_PATH` in `backend/src/utils/config.py`.

> Do not commit model weights.

### C. Run the frontend

From the project folder:

```bash
cd frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

The app also allows changing the backend URL from the settings icon, and the value is saved on the device. Use the **Search mode** chips above the question box to switch between hybrid, keyword and semantic retrieval.

Connection examples:

- Desktop / Flutter web: `http://127.0.0.1:8000`
- Android emulator: `http://10.0.2.2:8000`
- Physical Android device over USB (wired):

  ```bash
  adb reverse tcp:8000 tcp:8000
  ```

  Keep the backend on `127.0.0.1` and the app URL at `http://127.0.0.1:8000`.

- Physical device over Wi-Fi/LAN: start the backend with `--host 0.0.0.0`, allow port 8000 through the firewall, then set the app URL to `http://<PC-LAN-IP>:8000`.

### D. API endpoints

| Method | Path | Purpose |
|---|---|---|
| `GET` | `/health` | Readiness: index and model present |
| `POST` | `/ask` | Grounded answer with sources; optional `mode` field |
| `GET` | `/documents` | Document library and corpus counts |
| `POST` | `/ingest` | Start URL ingestion job |
| `GET` | `/ingest/{job_id}` | Poll ingestion progress |
| `DELETE` | `/documents/{id}` | Delete a document and rebuild the index |
| `GET` | `/evaluation` | Dashboard metrics |
| `GET` | `/models` | Local model probe |

`POST /ask` body:

```json
{"question": "How does a polite crawler behave?", "mode": "hybrid"}
```

Accepted `mode` values are `hybrid`, `tfidf` and `semantic`. The field is optional; when omitted, the backend uses `RETRIEVAL_MODE` from `backend/src/utils/config.py`.

Full request/response schemas are in `backend/docs/frontend_integration.md`.

### E. Tests

```bash
cd backend
python -m unittest discover -s tests -p 'test_*.py'

cd ../frontend
flutter analyze
flutter test
```