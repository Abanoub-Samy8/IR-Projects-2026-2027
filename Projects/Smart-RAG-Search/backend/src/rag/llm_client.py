"""Local LLM adapter.

The LLM is not a CS418 topic; it is an integration choice. This project uses a
local GGUF model through ``llama-cpp-python`` so the demo runs offline and does
not need an external API key.
"""

from __future__ import annotations

from pathlib import Path

from src.utils import config

_llm = None


def get_model_path(model_path: str | Path | None = None) -> Path:
    """Return the local GGUF model path."""
    return Path(model_path) if model_path else Path(config.LLM_MODEL_PATH)


def load_llm(model_path: str | Path | None = None):
    """Load the local GGUF model once and reuse it."""
    global _llm
    if _llm is not None:
        return _llm

    path = get_model_path(model_path)
    if not path.exists():
        raise FileNotFoundError(
            f"Local LLM model not found: {path}. "
            f"Download {config.LLM_MODEL_FILE} from {config.LLM_MODEL_REPO} "
            f"and place it at {path}."
        )

    try:
        from llama_cpp import Llama
    except ImportError as exc:
        raise ImportError(
            "llama-cpp-python is required for the local LLM. "
            "Install dependencies from requirements.txt."
        ) from exc

    _llm = Llama(
        model_path=str(path),
        n_ctx=config.LLM_CONTEXT_SIZE,
        verbose=False,
    )
    return _llm


def generate(prompt: str, model_path: str | Path | None = None) -> str:
    """Generate an answer using the local LLM with low temperature."""
    llm = load_llm(model_path)
    response = llm(
        prompt,
        max_tokens=config.LLM_MAX_TOKENS,
        temperature=config.LLM_TEMPERATURE,
        stop=["</s>", "QUESTION:", "\nQUESTION:"],
    )
    text = response["choices"][0]["text"].strip()
    return text
