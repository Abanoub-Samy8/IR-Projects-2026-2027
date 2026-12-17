"""Single source of truth for every number and string in the project."""

from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = PROJECT_ROOT / "data"
RAW_DIR = DATA_DIR / "raw"
CLEAN_DIR = DATA_DIR / "clean"
TOKENS_DIR = DATA_DIR / "tokens"
META_DIR = DATA_DIR / "meta"
INDEX_DIR = DATA_DIR / "index"
EVAL_DIR = DATA_DIR / "eval"

INDEX_JSON = INDEX_DIR / "index.json"

PAGES_JSONL = META_DIR / "pages.jsonl"
CRAWL_REPORT_JSON = META_DIR / "crawl_report.json"
DEDUP_REPORT_JSON = META_DIR / "dedup_report.json"
DOCUMENTS_JSON = META_DIR / "documents.json"

JOBS_DIR = DATA_DIR / "jobs"
ASK_EVENTS_JSONL = EVAL_DIR / "ask_events.jsonl"
EVAL_METRICS_JSON = EVAL_DIR / "metrics.json"

SEED_URL = "https://docs.python.org/3/tutorial/"
MAX_PAGES = 40
MAX_DEPTH = 2
CRAWL_DELAY = 1.0
USER_AGENT = "CS418-CourseProject/1.0 (university project)"
WORKERS_K = 3

REQUEST_TIMEOUT = 10
MAX_RETRIES = 2
PER_HOST_CAP = 40

SIMHASH_BITS = 64
SIMHASH_MAX_DIST = 3

CHUNK_WORDS = 200
CHUNK_OVERLAP = 30
TOP_K = 5  # used when generating retrieval-evaluation metrics
# Each extra chunk adds ~25s of CPU prompt evaluation. Three chunks are enough
# to ground an answer and keep /ask responsive.
ANSWER_TOP_K = 3
RETRIEVAL_MIN_SCORE = 0.15  # refuse when top cosine score is below this

# Ranking refinements: TF-IDF alone over-ranks link/reference lists because a
# term like "cancer" repeats densely there. Lead chunks and title/section
# matches are better evidence, while reference-like sections are mostly noise.
FIELD_MATCH_BOOST = 1.35
LEAD_CHUNK_BOOST = 2.5
LEAD_CHUNK_BOOST_GENERAL = 1.25
NOISY_SECTION_PENALTY = 0.35
NOISY_SECTIONS = {
    "see also",
    "references",
    "further reading",
    "external links",
    "notes",
    "bibliography",
}

# Retrieval mode: lexical TF-IDF is the course baseline (Sections 6&7);
# "hybrid" fuses it with dense vectors from the ChromaDB store below.
RETRIEVAL_MODE = "hybrid"  # "hybrid" | "tfidf" | "semantic"

# Semantic retrieval (ChromaDB). The vector store lives outside the TF-IDF
# index so either side can be rebuilt independently.
CHROMA_DIR = DATA_DIR / "chroma"
CHROMA_COLLECTION = "chunks"
SEMANTIC_TOP_K = 20
HYBRID_LEXICAL_TOP_K = 20
HYBRID_LEXICAL_WEIGHT = 1.0
HYBRID_SEMANTIC_WEIGHT = 1.0
RRF_K = 60  # Reciprocal Rank Fusion constant

# API server (Flutter integration)
# 0.0.0.0 listens on all network interfaces so other devices on the same
# Wi-Fi/LAN can reach the backend (use the host PC's LAN IP from the client).
# Use 127.0.0.1 if you want local-only access.
API_HOST = "0.0.0.0"
API_PORT = 8000
CORS_ORIGINS = [
    "http://localhost",
    "http://127.0.0.1",
    "http://localhost:5173",
    "http://localhost:3000",
    "http://localhost:8080",
]
# Regex covers localhost + common private LAN IPs (Flutter web/dev on another device).
CORS_ORIGIN_REGEX = (
    r"https?://("
    r"localhost|127\.0\.0\.1|"
    r"10\.\d{1,3}\.\d{1,3}\.\d{1,3}|"
    r"192\.168\.\d{1,3}\.\d{1,3}|"
    r"172\.(1[6-9]|2\d|3[0-1])\.\d{1,3}\.\d{1,3}"
    r")(:\d+)?"
)

# LLM is not a CS418 course topic; it is integration for the RAG demo.
# We use a LOCAL model through llama-cpp-python (no external API, no API key).
# Download a GGUF model file and set LLM_MODEL_PATH, or place the default file
# under data/models/.
LLM_BACKEND = "llama_cpp"  # local library backend
LLM_MODEL_REPO = "Qwen/Qwen2.5-1.5B-Instruct-GGUF"
LLM_MODEL_FILE = "qwen2.5-1.5b-instruct-q4_k_m.gguf"
LLM_MODEL_PATH = DATA_DIR / "models" / LLM_MODEL_FILE
LLM_CONTEXT_SIZE = 4096
LLM_MAX_TOKENS = 128
LLM_TEMPERATURE = 0.2
