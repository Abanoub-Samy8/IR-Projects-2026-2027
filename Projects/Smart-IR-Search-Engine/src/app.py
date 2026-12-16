import html
import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs, urlparse
from step3_search_engine import load_engine_data, search_bm25_bonus, search_cosine

DOCS_BY_ID, INDEX_DATA = load_engine_data()


def load_eval_report() -> dict:
    if os.path.exists("evaluation_report.json"):
        with open("evaluation_report.json", "r", encoding="utf-8") as f:
            return json.load(f)
    return {"best_setting": "N/A", "comparisons": []}


def render_page(query: str = "inverted index tf idf", model: str = "cosine") -> str:
    results = (
        search_bm25_bonus(query, DOCS_BY_ID, INDEX_DATA, top_k=5)
        if model == "bm25"
        else search_cosine(query, DOCS_BY_ID, INDEX_DATA, top_k=5)
    )
    report = load_eval_report()

    cards_html = ""
    for item in results:
        cards_html += f"""
        <div class="card">
            <div class="meta">
                <span class="badge">Rank #{item['rank']}</span>
                <span class="score">Score: {item['score']}</span>
            </div>
            <h3>{html.escape(item['title'])}</h3>
            <div class="url">{html.escape(item['url'])}</div>
            <p class="snippet">{html.escape(item['snippet'])}</p>
        </div>
        """
    if not cards_html:
        cards_html = '<div class="card"><p>No matching documents found for this query.</p></div>'

    eval_rows_html = ""
    for row in report.get("comparisons", []):
        eval_rows_html += f"""
        <tr>
            <td>{html.escape(row['setting'])}</td>
            <td>{row['avg_precision']}</td>
            <td>{row['avg_recall']}</td>
            <td>{row['avg_p@5']}</td>
            <td>{row['map']}</td>
            <td>{row['mrr']}</td>
        </tr>
        """

    cos_sel = "selected" if model == "cosine" else ""
    bm25_sel = "selected" if model == "bm25" else ""

    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Smart-IR-Search-Engine</title>
<style>
  body {{ font-family: Arial, sans-serif; background: #0f172a; color: #e2e8f0; margin: 0; padding: 24px; }}
  .container {{ max-width: 960px; margin: auto; }}
  .header {{ background: #1e293b; padding: 20px; border-radius: 12px; margin-bottom: 20px; border: 1px solid #334155; }}
  .header h1 {{ margin: 0 0 6px 0; color: #38bdf8; }}
  .team {{ color: #94a3b8; font-size: 14px; }}
  form {{ display: flex; gap: 10px; margin-bottom: 24px; flex-wrap: wrap; }}
  input[type="text"] {{ flex: 1; min-width: 240px; padding: 12px 14px; border-radius: 8px; border: 1px solid #475569; background: #0f172a; color: #fff; font-size: 15px; }}
  select, button {{ padding: 12px 16px; border-radius: 8px; border: none; font-size: 15px; cursor: pointer; }}
  select {{ background: #1e293b; color: #e2e8f0; border: 1px solid #475569; }}
  button {{ background: #0284c7; color: #fff; font-weight: bold; }}
  button:hover {{ background: #0369a1; }}
  .card {{ background: #1e293b; padding: 16px; border-radius: 10px; margin-bottom: 14px; border: 1px solid #334155; }}
  .meta {{ display: flex; justify-content: space-between; margin-bottom: 8px; }}
  .badge {{ background: #0ea5e9; color: #0f172a; padding: 3px 10px; border-radius: 999px; font-weight: bold; font-size: 12px; }}
  .score {{ color: #34d399; font-weight: bold; font-size: 13px; }}
  .url {{ color: #60a5fa; font-size: 13px; margin-bottom: 8px; }}
  .snippet {{ color: #cbd5e1; margin: 0; line-height: 1.5; }}
  .panel {{ background: #1e293b; padding: 18px; border-radius: 12px; margin-top: 28px; border: 1px solid #334155; overflow-x: auto; }}
  table {{ width: 100%; border-collapse: collapse; margin-top: 10px; font-size: 14px; }}
  th, td {{ padding: 10px; border-bottom: 1px solid #334155; text-align: left; }}
  th {{ color: #38bdf8; }}
</style>
</head>
<body>
<div class="container">
  <div class="header">
    <h1>Smart-IR-Search-Engine</h1>
    <div class="team">Team: Ibrahim Youssef Fathi | Ahmed Farid Mohamed | Ahmed Hegazy Helmy | Hamada Arafa</div>
  </div>

  <form method="GET" action="/">
    <input type="text" name="q" value="{html.escape(query)}" placeholder="Enter search query..." required />
    <select name="model">
      <option value="cosine" {cos_sel}>Cosine Similarity (TF-IDF)</option>
      <option value="bm25" {bm25_sel}>BM25 (Bonus)</option>
    </select>
    <button type="submit">Search</button>
  </form>

  <h2>Top Results for: "{html.escape(query)}"</h2>
  {cards_html}

  <div class="panel">
    <h2>Evaluation & Optimization Summary (10 Test Queries)</h2>
    <div class="team">Best Setting: {html.escape(str(report.get('best_setting', '')))}</div>
    <table>
      <thead>
        <tr>
          <th>Setting</th>
          <th>Precision</th>
          <th>Recall</th>
          <th>P@5</th>
          <th>MAP</th>
          <th>MRR</th>
        </tr>
      </thead>
      <tbody>
        {eval_rows_html}
      </tbody>
    </table>
  </div>
</div>
</body>
</html>"""


class SearchHandler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        parsed = urlparse(self.path)
        params = parse_qs(parsed.query)
        query = params.get("q", ["inverted index tf idf"])[0]
        model = params.get("model", ["cosine"])[0]

        page_html = render_page(query=query, model=model).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(page_html)))
        self.end_headers()
        self.wfile.write(page_html)

    def log_message(self, format: str, *args) -> None:
        return


if __name__ == "__main__":
    port = 8000
    server = HTTPServer(("127.0.0.1", port), SearchHandler)
    print(f"Search Engine UI running at: http://127.0.0.1:{port}")
    print("Press Ctrl+C to stop.")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nServer stopped.")
