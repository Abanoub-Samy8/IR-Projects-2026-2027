# Frontend — Smart RAG Search Flutter Client

Flutter client for the Smart RAG Search backend. It asks grounded questions against the indexed corpus and lets the user select the retrieval strategy for each question.

The project-level README is at `../README.md`. This file contains frontend-specific notes.

## Run

Start the backend first, then:

```bash
cd frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

The backend URL can also be changed from the settings icon in the app bar and is saved on the device.

## Screens

- **Ask** — grounded answer, source cards, relevance scores, refusal/offline/error states, animated query pipeline, and a **Search mode** selector.
- **Search mode** — choose **Hybrid** (TF-IDF + vectors), **Keyword** (TF-IDF only), or **Semantic** (vector similarity only); the choice is sent as `mode` in `POST /ask` and saved on the device.
- **Corpus** — add a page by URL, follow real ingestion job progress, list documents, remove documents.
- **Dataflow** — interactive visual stages for chunking, tokenization, stop words, stemming/lemmatization, and TF-IDF/vector storage.
- **Evaluation** — retrieval, answer, and corpus-health dashboard.
- **Course Lectures & Sections** — documentation hub linked to the relevant app screens.

## Connection examples

| Scenario | Backend command | Frontend base URL |
|---|---|---|
| Same computer / desktop browser | `python app.py serve --host 127.0.0.1 --port 8000` | `http://127.0.0.1:8000` |
| Android emulator | `python app.py serve --host 127.0.0.1 --port 8000` | `http://10.0.2.2:8000` |
| Physical Android phone over USB (wired) | `python app.py serve --host 127.0.0.1 --port 8000` | `http://127.0.0.1:8000` after `adb reverse` |
| Physical phone/tablet over Wi-Fi | `python app.py serve --host 0.0.0.0 --port 8000` | `http://<PC-LAN-IP>:8000` |

USB / wired (recommended while developing):

```bash
adb reverse tcp:8000 tcp:8000
```

Keep the backend on `127.0.0.1` and the app URL at `http://127.0.0.1:8000`.

Wi-Fi / LAN:

1. Connect phone and computer to the same network.
2. Start backend: `python app.py serve --host 0.0.0.0 --port 8000`.
3. Allow TCP port 8000 through the firewall (Windows example):

   ```powershell
   New-NetFirewallRule -DisplayName "Smart RAG Search API 8000" -Direction Inbound -Protocol TCP -LocalPort 8000 -Action Allow -Profile Private,Public
   ```

4. Verify: `http://<PC-LAN-IP>:8000/health`.
5. Set the app URL to `http://<PC-LAN-IP>:8000`.

If Wi-Fi is isolated or the firewall blocks the port, use USB `adb reverse`.

## Tests

```bash
flutter analyze
flutter test
```

## Backend contract

The app expects the FastAPI endpoints documented in `../backend/docs/frontend_integration.md`. `POST /ask` accepts an optional `mode` field with value `hybrid`, `tfidf` or `semantic`.
