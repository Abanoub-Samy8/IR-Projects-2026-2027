# Smart-IR-Search-Engine

## Project Title
**Smart-IR-Search-Engine** — Information Retrieval Course Project (10 Required Steps).

## Team Members
- Ibrahim Youssef Fathi
- Ahmed Farid Mohamed
- Ahmed Hegazy Helmy
- Hamada Arafa

## Project Description
A modular Information Retrieval search engine implemented in Python covering all 10 required steps:
1. **Document Collection (`step1_crawler.py`):** Crawls 110 interconnected HTML pages using Breadth-First Search (BFS) and `BeautifulSoup`, saving output to `documents.json`.
2. **Text Preprocessing (`step2_indexer.py`):** Applies tokenization, lowercasing, stop words removal, and Porter stemming.
3. **Inverted Index (`step2_indexer.py`):** Maps each stemmed term to `{doc_id: tf}`.
4. **TF-IDF Document Vectors (`step2_indexer.py`):** Computes weights using $w = (1 + \log_{10}(tf)) \times \log_{10}(N / df)$ and stores them in `index_data.json`.
5. **Query Processing & Ranking (`step3_search_engine.py`):** Preprocesses queries, computes **Cosine Similarity** (and **BM25** bonus), ranks documents, and returns top results with `Rank`, `Score`, `Title`, `URL`, and `Snippet`.
6. **Evaluation & Optimization (`step4_evaluate_optimize.py`):** Evaluates 10 test queries (`Precision`, `Recall`, `P@5`, `MAP`, `MRR`) across 3 configurations and saves results to `evaluation_report.json`.
7. **Web Interface (`app.py`):** Local browser UI for interactive search and viewing evaluation metrics.

## Technologies and Tools Used
- Python 3
- BeautifulSoup4 (`bs4`)
- Standard Library (`json`, `math`, `re`, `collections`, `http.server`)

## How to Run the Project
1. Install dependencies:
   ```bash
   pip install -r requirements.txt
