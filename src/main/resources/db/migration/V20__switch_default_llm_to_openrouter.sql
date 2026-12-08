-- Replace Ollama defaults with OpenRouter free-tier cloud defaults (zero VPS RAM overhead)
ALTER TABLE ai_settings
    MODIFY COLUMN llm_provider VARCHAR(30) NOT NULL DEFAULT 'openrouter',
    MODIFY COLUMN llm_model VARCHAR(120) NOT NULL DEFAULT 'meta-llama/llama-3.3-70b-instruct:free',
    MODIFY COLUMN llm_api_base VARCHAR(255) NULL DEFAULT 'https://openrouter.ai/api/v1';

UPDATE ai_settings
SET llm_provider = 'openrouter',
    llm_model = 'meta-llama/llama-3.3-70b-instruct:free',
    llm_api_base = 'https://openrouter.ai/api/v1'
WHERE llm_provider = 'ollama' OR llm_provider IS NULL OR llm_provider = '';
