"""Stop-word removal unit.

Course refs:
- Section2.ipynb
- section_assignment01_tokenization.ipynb
"""

from __future__ import annotations

try:
    import nltk
    from nltk.corpus import stopwords as nltk_stopwords
except Exception:  # pragma: no cover
    nltk = None
    nltk_stopwords = None

_FALLBACK_STOPWORDS = {
    "a", "an", "and", "are", "as", "at", "be", "by", "for", "from", "has", "he",
    "in", "is", "it", "its", "of", "on", "that", "the", "to", "was", "were", "will", "with",
    "this", "that", "these", "those", "i", "you", "we", "they", "them", "or", "if", "but",
}


def get_stopwords() -> set[str]:
    if nltk is None or nltk_stopwords is None:
        return set(_FALLBACK_STOPWORDS)
    try:
        nltk.data.find("corpora/stopwords")
    except LookupError:
        try:
            nltk.download("stopwords", quiet=True)
        except Exception:
            return set(_FALLBACK_STOPWORDS)
    except Exception:
        return set(_FALLBACK_STOPWORDS)
    try:
        return set(nltk_stopwords.words("english"))
    except Exception:
        return set(_FALLBACK_STOPWORDS)


def remove_stopwords(tokens: list[str]) -> list[str]:
    stopwords = get_stopwords()
    return [t for t in tokens if t not in stopwords]


def stopword_stats(tokens: list[str]) -> dict[str, float | int]:
    stopwords = get_stopwords()
    removed = [t for t in tokens if t in stopwords]
    kept = [t for t in tokens if t not in stopwords]
    total = len(tokens)
    removed_count = len(removed)
    pct = (removed_count / total * 100.0) if total else 0.0
    return {
        "total": total,
        "removed_count": removed_count,
        "kept_count": len(kept),
        "removed_percent": pct,
    }
