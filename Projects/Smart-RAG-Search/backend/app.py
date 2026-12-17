"""CLI entry point: crawl | build | ask. Owner: Asser Mohammed.

Study before wiring:
  - Section4.ipynb - Section 04 (crawl loop).
  - Section5.ipynb - crawl -> documents -> tokens -> stems.
  - Section6&7.ipynb - TF-IDF scoring + cosine ranking (index + retrieval).
The RAG/API/Flutter layer is integration, not a course notebook.

Commands:
  python app.py crawl --seed ... --max-pages 40
  python app.py build
  python app.py ask "question here"
  python app.py eval
  python app.py serve --host 127.0.0.1 --port 8000
"""

from __future__ import annotations

import argparse
import json
import logging
from pathlib import Path

from src.utils import config


def _cmd_crawl(args: argparse.Namespace) -> None:
    from src.crawling.crawler import crawl

    records = crawl(seed=args.seed, max_pages=args.max_pages, max_depth=args.max_depth)
    print(
        json.dumps(
            {
                "command": "crawl",
                "pages_fetched": len(records),
                "raw_dir": str(config.RAW_DIR),
                "pages_jsonl": str(config.PAGES_JSONL),
                "crawl_report": str(config.CRAWL_REPORT_JSON),
            },
            indent=2,
        )
    )



def _cmd_build(_: argparse.Namespace) -> None:
    from src.services.pipeline import rebuild_index

    summary = rebuild_index()
    print(json.dumps({"command": "build", **summary}, indent=2, ensure_ascii=False))


def _cmd_eval(_: argparse.Namespace) -> None:
    from src.eval.metrics import build_snapshot, save_snapshot

    snapshot = build_snapshot()
    path = save_snapshot(snapshot)
    print(json.dumps({"command": "eval", "snapshot": path}, indent=2))


def _cmd_ask(args: argparse.Namespace) -> None:
    from src.rag.answer import answer

    payload = answer(args.question, k=config.ANSWER_TOP_K, mode=args.mode)
    print(json.dumps(payload, ensure_ascii=False))


def _cmd_serve(args: argparse.Namespace) -> None:
    import uvicorn

    uvicorn.run("src.api.server:app", host=args.host, port=args.port, reload=False)


def main() -> None:
    parser = argparse.ArgumentParser(description="Smart RAG Search CLI")
    parser.add_argument("--verbose", action="store_true", help="Enable info logging")
    sub = parser.add_subparsers(dest="command", required=True)

    crawl_parser = sub.add_parser("crawl", help="Crawl seed into data/raw and data/meta")
    crawl_parser.add_argument("--seed", default=config.SEED_URL)
    crawl_parser.add_argument("--max-pages", type=int, default=config.MAX_PAGES)
    crawl_parser.add_argument("--max-depth", type=int, default=config.MAX_DEPTH)
    crawl_parser.set_defaults(func=_cmd_crawl)

    build_parser = sub.add_parser("build", help="Build clean/tokens/index from crawled data")
    build_parser.set_defaults(func=_cmd_build)

    ask_parser = sub.add_parser("ask", help="Ask a question against the index")
    ask_parser.add_argument("question")
    ask_parser.add_argument(
        "--mode",
        choices=("hybrid", "tfidf", "semantic"),
        default=None,
        help="Retrieval mode; defaults to RETRIEVAL_MODE in src/utils/config.py",
    )
    ask_parser.set_defaults(func=_cmd_ask)

    eval_parser = sub.add_parser("eval", help="Write evaluation metrics for the dashboard")
    eval_parser.set_defaults(func=_cmd_eval)

    serve_parser = sub.add_parser("serve", help="Run FastAPI server for Flutter integration")
    serve_parser.add_argument("--host", default=config.API_HOST)
    serve_parser.add_argument("--port", type=int, default=config.API_PORT)
    serve_parser.set_defaults(func=_cmd_serve)

    args = parser.parse_args()
    logging.basicConfig(
        level=logging.INFO if args.verbose else logging.WARNING,
        format="%(levelname)s %(name)s: %(message)s",
    )
    args.func(args)


if __name__ == "__main__":
    main()
