from app.orchestrator.recommendations import (
    detect_recommendation_intent,
    format_recommendation_reply,
)


def test_detects_football_shoe_recommendations_en_and_vi():
    en = detect_recommendation_intent("Can you recommend football shoes for me?")
    assert en is not None
    assert en.profile.key == "football"
    assert en.search_query == "Football"

    vi = detect_recommendation_intent("Gợi ý giày đá bóng nam dưới 4 triệu")
    assert vi is not None
    assert vi.profile.key == "football"
    assert vi.category == "Nam"
    assert vi.max_price == 4_000_000


def test_detects_running_and_basketball_recommendations():
    run = detect_recommendation_intent("Gợi ý giày chạy bộ nam")
    assert run is not None
    assert run.profile.key == "running"
    assert run.category == "Nam"

    bball = detect_recommendation_intent("Recommend basketball shoes under 5m")
    assert bball is not None
    assert bball.profile.key == "basketball"
    assert bball.max_price == 5_000_000


def test_does_not_hijack_size_guide_or_return_policy():
    assert detect_recommendation_intent("Hướng dẫn chọn size giày Nike") is None
    assert detect_recommendation_intent("Nike shoe size guide") is None
    assert detect_recommendation_intent("Chính sách đổi trả 30 ngày") is None
    assert detect_recommendation_intent("Track my order status") is None


def test_formats_explanation_and_short_product_hyperlinks():
    intent = detect_recommendation_intent("recommend football shoes")
    assert intent is not None
    sample_products = [
        {
            "id": 20241,
            "name": "F.C. Barcelona 2026/27 Stadium Home",
            "category": "Nam",
            "type": "Football",
            "price": 2399000,
            "salePrice": None,
            "colorCount": 1,
        },
        {
            "id": 20301,
            "name": "Nike Mercurial Vapor 16 Elite",
            "category": "Nam",
            "type": "Football",
            "price": 6899000,
            "salePrice": None,
            "colorCount": 3,
        },
        {
            "id": 20302,
            "name": "Nike Phantom GX 2 Pro",
            "category": "Unisex",
            "type": "Football",
            "price": 4299000,
            "salePrice": 3799000,
            "colorCount": 2,
        },
    ]
    text, suggestions = format_recommendation_reply(intent, sample_products, locale="en")
    assert "[Nike Mercurial Vapor 16 Elite](/products/20301)" in text
    assert "[Nike Phantom GX 2 Pro](/products/20302)" in text
    assert "Barcelona" not in text  # Excludes jerseys when recommending football shoes
    assert "traction" in text.lower()
    assert "eu" not in text.lower()  # Must NOT dump shoe size table
    assert len(suggestions) >= 2


def test_admin_can_list_available_football_shoes_with_edit_links():
    intent = detect_recommendation_intent("list football shoes that are still available")
    assert intent is not None
    assert intent.profile.key == "football"
    sample_products = [
        {
            "id": 20365,
            "name": "Nike Mercurial Vapor 17 Pro",
            "category": "Unisex",
            "type": "Football",
            "price": 4109000,
            "salePrice": 3287200,
            "colorCount": 2,
        }
    ]
    text, _ = format_recommendation_reply(intent, sample_products, locale="en", channel="admin")
    assert "[Nike Mercurial Vapor 17 Pro](/products/20365)" in text
    assert "[Edit](/admin/product/edit/20365)" in text
