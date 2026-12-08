from pathlib import Path
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    spring_internal_url: str = "http://localhost:8080"
    ai_internal_service_token: str = "dev-internal-service-token-change-me"
    ai_internal_jwt_secret: str = "dev-ai-internal-jwt-secret-must-be-at-least-32-bytes-long"
    internal_jwt_issuer: str = "vietwear-app"
    internal_jwt_audience: str = "vietwear-mcp-internal"

    redis_url: str = "redis://localhost:6379/0"
    qdrant_url: str = "http://localhost:6333"
    qdrant_collection: str = "vietwear_knowledge"

    gemini_api_key: str = ""
    openai_api_key: str = ""

    langfuse_public_key: str = ""
    langfuse_secret_key: str = ""
    langfuse_base_url: str = "https://cloud.langfuse.com"
    langfuse_host: str = ""

    qdrant_use_fastembed: bool = True
    qdrant_dense_model: str = "sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2"
    qdrant_sparse_model: str = "Qdrant/bm25"

    prompts_dir: Path = Path(__file__).resolve().parent.parent / "prompts"
    config_dir: Path = Path(__file__).resolve().parent.parent / "config"
    knowledge_base_dir: Path = Path(__file__).resolve().parent.parent.parent / "docs" / "knowledge-base"


settings = Settings()
