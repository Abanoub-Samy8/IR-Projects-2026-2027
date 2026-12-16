import json
import os
from collections import deque
from bs4 import BeautifulSoup

TOPICS = [
    (
        "Information Retrieval Basics",
        "Information retrieval systems find relevant unstructured text documents from large collections using indexing and ranking models.",
    ),
    (
        "Inverted Index Data Structure",
        "An inverted index maps every unique term to a posting list of document IDs and term frequencies for fast search.",
    ),
    (
        "TF-IDF Weighting Scheme",
        "TF-IDF assigns higher weights to terms that appear frequently in a document but rarely across the entire corpus.",
    ),
    (
        "Cosine Similarity Ranking",
        "Cosine similarity measures the cosine of the angle between a query vector and a document vector in vector space.",
    ),
    (
        "BM25 Probabilistic Model",
        "Okapi BM25 improves TF-IDF by adding term frequency saturation and document length normalization.",
    ),
    (
        "Web Crawling Architecture",
        "A web crawler starts from seed URLs, uses a FIFO queue for Breadth-First Search, and parses links from HTML pages.",
    ),
    (
        "Text Preprocessing Pipeline",
        "Text preprocessing includes tokenization, case folding, stop words removal, and Porter stemming to normalize words.",
    ),
    (
        "Evaluation Metrics MAP and MRR",
        "Search engines are evaluated using Precision, Recall, Precision at K, Mean Average Precision, and Mean Reciprocal Rank.",
    ),
    (
        "PageRank Link Analysis",
        "PageRank treats hyperlinks as votes of confidence to compute query-independent authority scores for web pages.",
    ),
    (
        "Vector Databases and Semantic Search",
        "Semantic search uses dense embeddings and cosine similarity to retrieve documents based on meaning rather than exact keywords.",
    ),
    (
        "Boolean Retrieval Model",
        "Boolean retrieval combines posting lists using AND, OR, and NOT operators to return exact matching documents.",
    ),
]


def generate_mock_web(folder: str = "mock_web", total_pages: int = 110) -> None:
    os.makedirs(folder, exist_ok=True)
    for i in range(1, total_pages + 1):
        topic_title, base_desc = TOPICS[(i - 1) % len(TOPICS)]
        sub_id = (i - 1) // len(TOPICS) + 1
        title = f"{topic_title} - Part {sub_id} (Article #{i})"

        next1 = (i % total_pages) + 1
        next2 = ((i + 4) % total_pages) + 1
        next3 = ((i + 11) % total_pages) + 1

        html_content = f"""<!DOCTYPE html>
<html lang="en">
<head><title>{title}</title></head>
<body>
    <h1>{title}</h1>
    <p>{base_desc} This article covers practical algorithms, mathematical formulas, and real search engine architectures in computer science.</p>
    <p>In lecture {sub_id}, students learn how {topic_title.lower()} improves search effectiveness and query response efficiency.</p>
    <nav>
        <a href="page_{next1}.html">Related Article {next1}</a>
        <a href="page_{next2}.html">See Also {next2}</a>
        <a href="page_{next3}.html">Next Topic {next3}</a>
    </nav>
</body>
</html>"""
        with open(os.path.join(folder, f"page_{i}.html"), "w", encoding="utf-8") as f:
            f.write(html_content)


def crawl_pages(
    start_page: str = "page_1.html", folder: str = "mock_web", max_pages: int = 110
) -> None:
    frontier = deque([start_page])
    visited = set()
    documents = []

    while frontier and len(documents) < max_pages:
        current_page = frontier.popleft()
        if current_page in visited:
            continue
        visited.add(current_page)

        file_path = os.path.join(folder, current_page)
        if not os.path.exists(file_path):
            continue

        with open(file_path, "r", encoding="utf-8") as f:
            soup = BeautifulSoup(f.read(), "html.parser")

        title = soup.title.string.strip() if soup.title else current_page
        paragraphs = [p.get_text(" ", strip=True) for p in soup.find_all("p")]
        body_text = " ".join(paragraphs)

        doc_id = len(documents) + 1
        documents.append(
            {
                "doc_id": doc_id,
                "url": f"https://ir-course.edu/{current_page}",
                "title": title,
                "content": body_text,
            }
        )

        for link in soup.find_all("a", href=True):
            href = link["href"].strip()
            if href not in visited:
                frontier.append(href)

    with open("documents.json", "w", encoding="utf-8") as out:
        json.dump(documents, out, indent=2, ensure_ascii=False)

    print(f"[Step 1 Done] Crawled {len(documents)} pages using BFS & BeautifulSoup.")
    print("Saved successfully to: documents.json")


if __name__ == "__main__":
    generate_mock_web(total_pages=110)
    crawl_pages(max_pages=110)
