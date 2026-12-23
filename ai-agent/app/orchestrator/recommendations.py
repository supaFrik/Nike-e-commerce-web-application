"""Live catalog product recommendation engine for VietWear Bloub AI.

Detects product/shoe recommendation queries (e.g., football shoes, running shoes,
basketball shoes, sneakers), queries live MySQL inventory via the Spring Boot MCP
`search_products` tool, explains why the category fits the customer's sport/need,
and returns concise clickable Markdown hyperlinks (`/products/{id}`).
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from typing import Any


@dataclass(frozen=True)
class SportProfile:
    key: str
    query: str
    keywords: tuple[str, ...]
    title_en: str
    title_vi: str
    explain_en: str
    explain_vi: str


SPORT_PROFILES: tuple[SportProfile, ...] = (
    SportProfile(
        key="football",
        query="Football",
        keywords=(
            "football", "soccer", "đá bóng", "da bong", "bóng đá", "bong da",
            "sân cỏ", "san co", "cleat", "mercurial", "phantom", "tiempo", "futsal",
        ),
        title_en="Nike Football Shoes",
        title_vi="Giày Đá Bóng Nike",
        explain_en=(
            "For football, you want lightweight lockdown, crisp ball touch, and responsive stud traction "
            "for quick cuts and sprints on the pitch. Here are our top in-stock picks for you:"
        ),
        explain_vi=(
            "Với bóng đá, bạn nên ưu tiên đôi giày ôm chân chắc chắn, cảm giác bóng thật chân và độ bám sân tốt "
            "để bứt tốc và xoay trở linh hoạt. Dưới đây là những mẫu đang có sẵn tại VietWear:"
        ),
    ),
    SportProfile(
        key="running",
        query="Running",
        keywords=(
            "running", "chạy bộ", "chay bo", "chạy", "jogging", "marathon",
            "pegasus", "alphafly", "vaporfly", "vomero", "invincible", "streakfly",
        ),
        title_en="Nike Running Shoes",
        title_vi="Giày Chạy Bộ Nike",
        explain_en=(
            "For running, responsive foam cushioning and breathable uppers help absorb impact and return "
            "energy mile after mile. Here are our top running picks currently in stock:"
        ),
        explain_vi=(
            "Với chạy bộ, đệm êm phản hồi lực tốt và thân giày thoáng khí giúp giảm chấn và giữ nhịp chạy bền bỉ hơn. "
            "Đây là những mẫu giày chạy bộ nổi bật đang có sẵn:"
        ),
    ),
    SportProfile(
        key="basketball",
        query="Basketball",
        keywords=(
            "basketball", "bóng rổ", "bong ro", "lebron", "kobe", "giannis",
            "ja 4", "ja 2", "ja 3", "kd ", "book 1", "sabrina",
        ),
        title_en="Nike Basketball Shoes",
        title_vi="Giày Bóng Rổ Nike",
        explain_en=(
            "Basketball shoes prioritize multidirectional court grip, ankle lockdown, and high-impact "
            "cushioning for explosive jumps and hard landings. Check out these in-stock models:"
        ),
        explain_vi=(
            "Giày bóng rổ cần độ bám sân đa hướng, ôm cổ chân vững chắc và bộ đệm giảm chấn tốt cho các pha bật nhảy. "
            "Mình gợi ý cho bạn các mẫu đang có sẵn:"
        ),
    ),
    SportProfile(
        key="tennis",
        query="Tennis",
        keywords=("tennis", "quần vợt", "quan vot", "pickleball", "nikecourt", "vapor pro"),
        title_en="Nike Tennis Shoes",
        title_vi="Giày Tennis Nike",
        explain_en=(
            "Tennis footwear focuses on lateral stability, durable outsoles, and quick court responsiveness "
            "for baseline slides and net sprints. Here are our current picks:"
        ),
        explain_vi=(
            "Giày tennis chú trọng độ ổn định khi di chuyển ngang và đế bền bám sân cứng. "
            "Bạn có thể tham khảo các mẫu đang có sẵn:"
        ),
    ),
    SportProfile(
        key="workouts",
        query="Workouts",
        keywords=("workout", "workouts", "gym", "training", "tập gym", "tap gym", "tập luyện", "tap luyen", "metcon"),
        title_en="Nike Training & Gym Shoes",
        title_vi="Giày Tập Gym & Training Nike",
        explain_en=(
            "For gym and cross-training, a flat, stable heel supports heavy lifts while flexible forefoot "
            "cushioning handles HIIT and agility drills. Here are great options in stock:"
        ),
        explain_vi=(
            "Với tập gym và training, phần đế vững giúp giữ thăng bằng tốt khi nâng tạ, đồng thời mũi giày linh hoạt cho các bài cardio. "
            "Dưới đây là các mẫu đang có sẵn:"
        ),
    ),
    SportProfile(
        key="golf",
        query="Golf",
        keywords=("golf", "đánh golf", "danh golf"),
        title_en="Nike Golf Shoes",
        title_vi="Giày Golf Nike",
        explain_en=(
            "Nike golf shoes combine rotational turf traction with all-day walking comfort across all 18 holes. "
            "Here are our available picks:"
        ),
        explain_vi=(
            "Giày golf Nike kết hợp độ bám cỏ ổn định khi xoay người swing cùng độ êm ái suốt 18 hố. "
            "Bạn xem qua các mẫu đang có sẵn nhé:"
        ),
    ),
    SportProfile(
        key="skateboarding",
        query="Skateboarding",
        keywords=("skate", "skateboarding", "trượt ván", "truot van", "sb dunk", "sb chron"),
        title_en="Nike SB Skateboarding Shoes",
        title_vi="Giày Trượt Ván Nike SB",
        explain_en=(
            "Nike SB models deliver close boardfeel, reinforced suede durability, and impact-ready soles "
            "for street and park sessions. Here are our in-stock picks:"
        ),
        explain_vi=(
            "Các mẫu Nike SB nổi bật với cảm giác ván nhạy, chất liệu bền bỉ và đế êm chịu lực tốt. "
            "Đây là các mẫu đang có sẵn:"
        ),
    ),
    SportProfile(
        key="lifestyle",
        query="Lifestyle",
        keywords=(
            "lifestyle", "casual", "đi chơi", "di choi", "hàng ngày", "hang ngay",
            "streetwear", "air force", "air max", "dunk", "jordan",
        ),
        title_en="Nike Lifestyle Sneakers",
        title_vi="Giày Sneaker Lifestyle Nike",
        explain_en=(
            "For everyday wear and street style, Nike Lifestyle sneakers pair timeless silhouettes with "
            "all-day comfort. Here are popular picks available right now:"
        ),
        explain_vi=(
            "Để mang đi học, đi làm hay dạo phố hằng ngày, dòng Nike Lifestyle mang lại phom dáng kinh điển và cảm giác êm ái cả ngày. "
            "Mình gợi ý cho bạn các mẫu đang có sẵn:"
        ),
    ),
)

MODEL_SPECIFIC_KEYWORDS = (
    "mercurial", "phantom", "tiempo", "pegasus", "alphafly", "vaporfly",
    "lebron", "jordan", "air force", "air max", "dunk", "metcon", "vomero", "ja 4",
)

RECOMMEND_INTENT_HINTS = (
    "recommend", "suggest", "best", "looking for", "want to buy", "need shoes",
    "show me", "find me", "which shoe", "what shoe", "pick a shoe",
    "list", "available", "in stock", "still available", "catalog",
    "gợi ý", "goi y", "tư vấn", "tu van", "mua giày", "mua giay",
    "liệt kê", "liet ke", "còn hàng", "con hang", "đang có", "có sẵn",
    "tìm giày", "tim giay", "nên mua", "nen mua", "giày nào", "giay nao",
    "mẫu giày", "mau giay", "giày đá bóng", "giay da bong",
    "giày chạy bộ", "giay chay bo", "giày bóng rổ", "giay bong ro",
    "football shoe", "soccer shoe", "running shoe", "basketball shoe",
    "tennis shoe", "gym shoe", "training shoe", "golf shoe", "skate shoe",
)

SIZE_GUIDE_ONLY_HINTS = (
    "size guide", "size chart", "chọn size", "chon size", "bảng size",
    "bang size", "đo chân", "do chan", "kích thước", "kich thuoc",
    "eu to us", "cm to eu",
)

POLICY_ONLY_HINTS = (
    "đổi trả", "return policy", "refund", "hoàn tiền", "bảo hành", "warranty",
    "vnpay", "thanh toán", "cancel", "hủy đơn", "trạng thái đơn", "order status",
    "track my order", "tình trạng đơn", "sop", "hitl", "customer 360",
)


APPAREL_EXCLUDE_KEYWORDS = (
    "stadium home", "stadium away", "stadium third", "jersey", "polo",
    "jacket", "fleece", "hoodie", "pullover", "shorts", "pants", "trouser",
    "tee", "t-shirt", "shirt", "kit", "backpack", "bag", "cap", "hat", "socks",
)

FOOTWEAR_BOOST_KEYWORDS = (
    "mercurial", "phantom", "tiempo", "pegasus", "alphafly", "vaporfly",
    "vomero", "lebron", "ja 4", "kobe", "dunk", "air force", "air max",
    "jordan", "metcon", "vapor pro", "chron", "shoe", "boot", "cleat",
    "elite", "pro", "club", "academy",
)


@dataclass(frozen=True)
class RecommendationIntent:
    profile: SportProfile
    search_query: str
    category: str | None
    max_price: int | None
    size: str | None = None
    wants_shoes: bool = True


def _extract_category(lowered: str) -> str | None:
    if re.search(r"\b(trẻ em|tre em|kids?|youth|junior)\b", lowered):
        return "Trẻ em"
    if re.search(r"\b(nữ|women'?s?|female|ladies)\b", lowered):
        return "Nữ"
    if re.search(r"\b(nam|men'?s?|male)\b", lowered):
        return "Nam"
    return None


def _extract_max_price(lowered: str) -> int | None:
    # Matches e.g. "dưới 4 triệu", "under 3.5m", "below 5000000"
    m = re.search(r"(?:dưới|duoi|under|below|<|<=)\s*(\d+(?:[.,]\d+)?)\s*(triệu|trieu|tr|m)\b", lowered)
    if m:
        val = float(m.group(1).replace(",", "."))
        return int(val * 1_000_000)
    m2 = re.search(r"(?:dưới|duoi|under|below|<|<=)\s*(\d{6,9})\b", lowered)
    if m2:
        return int(m2.group(1))
    return None


def _extract_size(lowered: str) -> str | None:
    match = re.search(r"\bsize\s*(\d{2})\b", lowered)
    return match.group(1) if match else None


def detect_recommendation_intent(message: str) -> RecommendationIntent | None:
    """Detect whether the user wants product/shoe recommendations rather than sizing/policy."""
    clean = (message or "").strip()
    if not clean:
        return None
    lowered = clean.lower()

    # Do NOT hijack pure size-guide or policy/order inquiries
    if any(k in lowered for k in SIZE_GUIDE_ONLY_HINTS) or any(k in lowered for k in POLICY_ONLY_HINTS):
        return None

    matched_profile: SportProfile | None = None
    for profile in SPORT_PROFILES:
        if any(kw in lowered for kw in profile.keywords):
            matched_profile = profile
            break

    has_rec_verb = any(k in lowered for k in RECOMMEND_INTENT_HINTS)
    has_shoe_word = bool(re.search(r"\b(shoes?|sneakers?|cleats?|boots?|giày|giay)\b", lowered))

    if matched_profile is None:
        if has_rec_verb and has_shoe_word:
            # Generic shoe recommendation -> default to Running / Lifestyle showcase
            matched_profile = SPORT_PROFILES[1]  # Running
        else:
            return None

    # Prefer specific Nike model name as search_query if user explicitly named one
    search_query = matched_profile.query
    for model_kw in MODEL_SPECIFIC_KEYWORDS:
        if model_kw in lowered:
            search_query = model_kw.strip().title()
            break

    return RecommendationIntent(
        profile=matched_profile,
        search_query=search_query,
        category=_extract_category(lowered),
        max_price=_extract_max_price(lowered),
        size=_extract_size(lowered),
        wants_shoes=has_shoe_word or matched_profile.key in ("football", "running", "basketball", "tennis", "skateboarding"),
    )


def prioritize_footwear(
    products: list[dict[str, Any]],
    *,
    wants_shoes: bool,
) -> list[dict[str, Any]]:
    if not products or not wants_shoes:
        return products
    non_apparel = [
        item for item in products
        if not any(kw in (item.get("name") or "").lower() for kw in APPAREL_EXCLUDE_KEYWORDS)
    ]
    pool = non_apparel if non_apparel else products
    return sorted(
        pool,
        key=lambda item: (
            0 if any(kw in (item.get("name") or "").lower() for kw in FOOTWEAR_BOOST_KEYWORDS) else 1
        ),
    )


def _format_vnd(amount: Any) -> str:
    try:
        n = int(round(float(amount)))
        return f"{n:,}".replace(",", ".") + " VND"
    except Exception:
        return str(amount)


def format_recommendation_reply(
    intent: RecommendationIntent,
    products: list[dict[str, Any]],
    *,
    locale: str,
    channel: str = "storefront",
) -> tuple[str, list[str]]:
    """Build a cheerful explanation + short clickable `/products/{id}` hyperlinks."""
    p = intent.profile
    is_vi = locale == "vi"
    is_admin = channel == "admin"

    if not products:
        if is_vi:
            msg = (
                f"Hiện tại chưa có mẫu **{p.title_vi}** phù hợp đúng bộ lọc bạn chọn. "
                f"Bạn có thể xem toàn bộ bộ sưu tập mới nhất tại [Danh sách sản phẩm](/products/list) "
                f"hoặc cho mình biết ngân sách và môn thể thao khác bạn quan tâm nhé!"
            )
            return msg, ["Gợi ý giày chạy bộ nam", "Gợi ý giày bóng rổ", "Hướng dẫn chọn size giày Nike"]
        msg = (
            f"We don't have an exact in-stock match for **{p.title_en}** with that filter right now. "
            f"You can browse our full lineup at [All Products](/products/list), or tell me another sport or budget and I'll find great options for you!"
        )
        return msg, ["Recommend running shoes", "Recommend basketball shoes", "Nike shoe size guide"]

    lines: list[str] = [
        f"### {p.title_vi if is_vi else p.title_en}",
        p.explain_vi if is_vi else p.explain_en,
        "",
    ]

    ranked = prioritize_footwear(products, wants_shoes=intent.wants_shoes)
    for item in ranked[:5]:
        pid = item.get("id")
        name = item.get("name") or "Nike Product"
        price = item.get("price")
        sale_price = item.get("salePrice")
        cat = item.get("category") or ""
        color_count = item.get("colorCount") or 0

        link = f"[{name}](/products/{pid})" if pid else f"**{name}**"
        if sale_price and float(sale_price) > 0 and price and float(sale_price) < float(price):
            price_str = f"**{_format_vnd(sale_price)}** (giá gốc {_format_vnd(price)})" if is_vi else f"**{_format_vnd(sale_price)}** (was {_format_vnd(price)})"
        elif price:
            price_str = f"**{_format_vnd(price)}**"
        else:
            price_str = ""

        meta_parts = [part for part in (cat, f"{color_count} màu" if (is_vi and color_count) else (f"{color_count} colors" if color_count else "")) if part]
        meta_str = f" — {', '.join(meta_parts)}" if meta_parts else ""
        if is_admin and pid:
            edit_link = f" ([Sửa](/admin/product/edit/{pid}))" if is_vi else f" ([Edit](/admin/product/edit/{pid}))"
            lines.append(f"- {link}: {price_str}{meta_str}{edit_link}")
        else:
            lines.append(f"- {link}: {price_str}{meta_str}")

    lines.append("")
    if is_vi:
        lines.append(
            "Bạn thích mẫu nào trong danh sách trên? Bấm trực tiếp vào tên sản phẩm để xem chi tiết, "
            "hoặc nhắn cho mình biết size chân / ngân sách để mình lọc kỹ hơn cho bạn nhé!"
        )
        suggestions = [
            "Hướng dẫn chọn size giày Nike",
            "Gợi ý giày chạy bộ nam",
            "Chính sách đổi trả 30 ngày",
        ]
    else:
        lines.append(
            "Which pair catches your eye? Click any product name above to view details, "
            "or share your budget or foot length and I'll help you narrow it down!"
        )
        suggestions = [
            "Nike shoe size guide",
            "Recommend running shoes",
            "30-day return policy",
        ]

    return "\n".join(lines), suggestions
