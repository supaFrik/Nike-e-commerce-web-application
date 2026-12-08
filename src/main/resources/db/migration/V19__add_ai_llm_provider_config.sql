-- Add dynamic LLM provider, model, base URL, and AES-GCM encrypted API key to ai_settings
ALTER TABLE ai_settings
    ADD COLUMN llm_provider VARCHAR(30) NOT NULL DEFAULT 'ollama',
    ADD COLUMN llm_model VARCHAR(120) NOT NULL DEFAULT 'qwen2.5:7b',
    ADD COLUMN llm_api_base VARCHAR(255) NULL DEFAULT 'http://host.docker.internal:11434',
    ADD COLUMN llm_api_key_encrypted TEXT NULL;

UPDATE ai_settings
SET llm_provider = 'ollama',
    llm_model = 'qwen2.5:7b',
    llm_api_base = 'http://host.docker.internal:11434'
WHERE id = 1;
