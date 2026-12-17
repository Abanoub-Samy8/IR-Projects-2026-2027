from __future__ import annotations

import time

from typing import Literal

from fastapi import BackgroundTasks, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import AnyHttpUrl, BaseModel, Field

from src.eval.metrics import build_snapshot
from src.rag.answer import answer
from src.services import documents as document_store
from src.services import jobs as job_store
from src.services import pipeline
from src.utils import config

from .telemetry import record_ask_event

app = FastAPI(title="Smart RAG Search API", version="0.3.0")

SearchMode = Literal["hybrid", "tfidf", "semantic"]

app.add_middleware(
    CORSMiddleware,
    allow_origins=config.CORS_ORIGINS,
    allow_origin_regex=config.CORS_ORIGIN_REGEX,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class AskRequest(BaseModel):
    question: str = Field(..., min_length=1)
    mode: SearchMode | None = None


class IngestRequest(BaseModel):
    url: AnyHttpUrl


@app.get("/health")
def health() -> dict:
    index_path = config.INDEX_JSON
    model_path = config.LLM_MODEL_PATH
    missing = []
    if not index_path.exists():
        missing.append(f"index missing: {index_path}")
    if not model_path.exists():
        missing.append(f"model missing: {model_path}")
    if missing:
        raise HTTPException(status_code=503, detail="; ".join(missing))
    return {"status": "ok"}


@app.get("/v1/models")
@app.get("/models")
def list_models() -> dict:
    """Compatibility endpoint for clients that probe available models."""
    model_id = config.LLM_MODEL_PATH.stem
    return {
        "object": "list",
        "data": [
            {
                "id": model_id,
                "object": "model",
                "owned_by": "local",
                "path": str(config.LLM_MODEL_PATH),
            }
        ],
    }


@app.post("/ask")
def ask(req: AskRequest) -> dict:
    question = req.question.strip()
    if not question:
        raise HTTPException(status_code=422, detail="question must not be empty")
    started = time.perf_counter()
    result = answer(question, k=config.ANSWER_TOP_K, mode=req.mode)
    try:
        record_ask_event(question, result, (time.perf_counter() - started) * 1000)
    except Exception:
        # Telemetry must never break an answer.
        pass
    return result


@app.get("/documents")
def list_documents() -> dict:
    """Documents currently available to the Ask tab, with corpus totals."""
    return document_store.document_payload()


@app.delete("/documents/{document_id}")
def delete_document(document_id: str) -> dict:
    """Delete a document's files and rebuild the index without it."""
    try:
        return pipeline.delete_document(document_id)
    except KeyError:
        raise HTTPException(status_code=404, detail=f"Document not found: {document_id}")


@app.post("/ingest", status_code=202)
def ingest_document(req: IngestRequest, background_tasks: BackgroundTasks) -> dict:
    """Start a background crawl → extract → dedup → chunk → index job."""
    url = str(req.url)
    job = job_store.create_job(url)
    background_tasks.add_task(pipeline.run_ingest, job["job_id"], url)
    return job


@app.get("/ingest/{job_id}")
def get_ingest_job(job_id: str) -> dict:
    try:
        return job_store.get_job(job_id)
    except KeyError:
        raise HTTPException(status_code=404, detail=f"Ingestion job not found: {job_id}")


@app.get("/evaluation")
@app.get("/metrics")
def evaluation() -> dict:
    """Snapshot used by the Evaluation dashboard."""
    snapshot = build_snapshot()
    try:
        from src.eval.metrics import save_snapshot

        save_snapshot(snapshot)
    except Exception:
        pass
    return snapshot
