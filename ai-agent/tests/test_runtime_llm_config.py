from app.routing.router import ModelRouter, build_litellm_target


def test_build_litellm_target_for_all_providers():
    m_or, extra_or = build_litellm_target(
        "openrouter",
        "meta-llama/llama-3.3-70b-instruct:free",
        "https://openrouter.ai/api/v1",
        "sk-or-v1-test",
    )
    assert m_or == "openai/meta-llama/llama-3.3-70b-instruct:free"
    assert extra_or["api_base"] == "https://openrouter.ai/api/v1"
    assert extra_or["api_key"] == "sk-or-v1-test"
    assert extra_or["extra_headers"]["X-Title"] == "VietWear AI"

    m_groq, extra_groq = build_litellm_target("groq", "llama-3.3-70b-versatile", "", "gsk_test")
    assert m_groq == "openai/llama-3.3-70b-versatile"
    assert extra_groq["api_base"] == "https://api.groq.com/openai/v1"
    assert extra_groq["api_key"] == "gsk_test"

    m_openai, extra_openai = build_litellm_target("openai", "gpt-4o-mini", "", "sk-test-123")
    assert m_openai == "openai/gpt-4o-mini"
    assert extra_openai["api_key"] == "sk-test-123"

    m_gemini, extra_gemini = build_litellm_target("gemini", "gemini-2.5-flash", "", "AIza-test")
    assert m_gemini == "gemini/gemini-2.5-flash"
    assert extra_gemini["api_key"] == "AIza-test"


def test_openrouter_free_tier_cost_is_zero():
    assert ModelRouter._estimate_cost("openai/meta-llama/llama-3.3-70b-instruct:free", 1000, 500) == 0.0
    assert ModelRouter._estimate_cost("openai/gpt-4o-mini", 1000, 500) > 0.0
