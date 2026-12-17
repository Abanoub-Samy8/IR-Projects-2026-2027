from __future__ import annotations

REFUSAL_TEXT = "not found in the corpus"


def build_prompt(question: str, chunks: list[dict]) -> str:
    """Instructions + labelled chunks + question; require citations and refusal."""
    lines: list[str] = [
        "You are a grounded RAG assistant for an information retrieval course project.",
        "Answer ONLY from the provided context.",
        "Do not use outside knowledge.",
        "Use the most relevant provided chunks even when they contain only part of the answer.",
        "Only refuse when no provided chunk is about the question's topic; then reply exactly: "
        + REFUSAL_TEXT,
        "When you answer, mention the source section/URL you used.",
        "",
        "CONTEXT:",
    ]
    for i, chunk in enumerate(chunks, start=1):
        title = chunk.get("title") or ""
        section = chunk.get("section") or ""
        url = chunk.get("url") or ""
        chunk_id = chunk.get("chunk_id") or ""
        text = chunk.get("text") or ""
        lines.append(f"[{i}] title: {title}")
        lines.append(f"section: {section}")
        lines.append(f"url: {url}")
        lines.append(f"chunk_id: {chunk_id}")
        lines.append(text)
        lines.append("")
    lines.append("QUESTION:")
    lines.append(question.strip())
    lines.append("")
    lines.append("ANSWER:")
    return "\n".join(lines)
