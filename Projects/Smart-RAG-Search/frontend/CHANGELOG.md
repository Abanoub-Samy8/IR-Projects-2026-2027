# Changelog

## 1.3.6+11

- Renamed the app to Smart RAG Search for a general indexed-corpus experience.
- Added a search-mode selector: Hybrid, Keyword (TF-IDF) and Semantic; the selected mode is sent to `POST /ask` and saved on the device.
- Added a Course Lectures & Sections Documentation drawer with lecture-tagged section navigation, active highlighting, and shortcuts to RAG Chat and Document Dataflow.
- Added structured course section documentation views (overview, IR/RAG importance, key mechanics/data structures, concrete examples, connected app flow links) for Data Acquisition/Crawling, Preprocessing, Stemming/Lemmatization, Inverted Index/Boolean Retrieval, TF-IDF/Cosine Ranking, and RAG Generation/Grounding.
- Integrated section navigation into the app shell without breaking existing tabs, query state, or theme behavior; added widget tests.

## 1.3.5+10

- Added Dataflow tab with an interactive document-to-vector pipeline inspector (source, chunking, tokenization, stop-word removal, stemming/lemmatization, embeddings/vector store) and responsive before/after panels.
- Replaced plain Ask loading with an animated live RAG query dialog showing query receipt, query embedding/terms, vector similarity search, context assembly, LLM synthesis/grounding, and answer-ready handoff.
- Added modular pipeline UI models/widgets/controllers for reuse and real/mock stage progression.
- Added query pipeline widget test.

## 1.3.4+9

- Added Dataflow tab with an interactive document-to-vector pipeline inspector (source, chunking, tokenization, stop-word removal, stemming/lemmatization, embeddings/vector store) and responsive before/after panels.
- Replaced plain Ask loading with an animated live RAG query dialog showing query receipt, query embedding/terms, vector similarity search, context assembly, LLM synthesis/grounding, and answer-ready handoff.
- Added modular pipeline UI models/widgets/controllers for reuse and real/mock stage progression.
- Added query pipeline widget test.

## 1.1.0+2

- Prior releases tracked in git history.
