"""Bilingual (EN/VI) cheerful & interactive conversational handler for VietWear Bloub AI.

Handles pure social / small-talk turns (greetings, how-are-you, mascot intro,
capabilities, thanks, goodbye) with warm, clean editorial prose (zero emojis)
and interactive follow-up suggestions, without interfering with product, sizing,
order, policy, or admin ops queries.
"""

from __future__ import annotations

import re
from dataclasses import dataclass

# Keywords indicating the user has an actual shopping/policy/ops intent
# (so mixed messages like "hello, check my order" go to RAG + MCP tools).
DOMAIN_INTENT_HINTS = (
    "size", "giày", "shoe", "sneaker", "nike", "air", "jordan", "pegasus", "dunk",
    "order", "đơn", "stock", "tồn kho", "sku", "price", "giá", "bao nhiêu",
    "coupon", "voucher", "mã giảm", "discount", "sale", "ship", "giao hàng",
    "return", "đổi trả", "refund", "hoàn tiền", "cancel", "hủy", "vnpay",
    "payment", "thanh toán", "cart", "giỏ hàng", "sop", "hitl", "customer 360",
    "chính sách", "policy", "bảo hành", "warranty", "chạy bộ", "running",
    "quần", "áo", "apparel", "túi", "balo", "nón", "mũ", "kích thước",
    "trạng thái", "status", "lỗi", "error", "khiếu nại", "complaint",
)

VI_WORD_RE = re.compile(
    r"\b(xin\s*chao|chao|cam\s*on|tam\s*biet|khoe\s*khong|ban\s*la\s*ai|ten\s*gi|giup\s*gi|shop|minh|ban|ad|oi)\b",
    re.IGNORECASE,
)

GREETING_RE = re.compile(
    r"^(?:hi+|he+y+|he+l+o+|yo+|sup|good\s+(?:morning|afternoon|evening|day)|"
    r"greetings|howdy|xin\s*chào|chào(?:\s+(?:bạn|shop|ad|admin|bloub|vietwear|em|anh|chị|mọi\s*người))?|"
    r"chao(?:\s+(?:ban|shop|ad|admin|bloub|vietwear))?|alo+|ê+)\b[!.,?~\s]*$",
    re.IGNORECASE,
)

HOW_ARE_YOU_RE = re.compile(
    r"^(?:(?:hi+|hey+|hello+|xin\s*chào|chào(?:\s*bạn)?)[,\s!]*)?"
    r"(?:how\s+are\s+you(?:\s+doing)?|how'?s\s+it\s+going|how\s+do\s+you\s+do|what'?s\s+up|"
    r"bạn\s+(?:có\s+)?khỏe\s+không|khỏe\s+không|bạn\s+ổn\s+không|hôm\s+nay\s+thế\s+nào|"
    r"ban\s+khoe\s+khong|khoe\s+khong)[!.,?~\s]*$",
    re.IGNORECASE,
)

WHO_ARE_YOU_RE = re.compile(
    r"^(?:who\s+are\s+you|what\s+is\s+your\s+name|what'?s\s+your\s+name|introduce\s+yourself|"
    r"are\s+you\s+(?:a\s+bot|an?\s+ai|bloub)|"
    r"bạn\s+là\s+ai|bạn\s+tên\s+(?:là\s+)?gì|tên\s+bạn\s+là\s+gì|bloub\s+là\s+(?:ai|gì)|"
    r"ban\s+la\s+ai|ban\s+ten\s+gi)[!.,?~\s]*$",
    re.IGNORECASE,
)

CAPABILITIES_RE = re.compile(
    r"^(?:(?:hi+|he+y+|he+l+o+|xin\s*ch[aà]o|ch[aà]o(?:\s+(?:b[aạ]n|shop|ad|admin|bloub|vietwear|em|anh|ch[ịi]))?)[,\s!]*)*"
    r"(?:help|what\s+can\s+you\s+do|how\s+can\s+you\s+help(?:\s+me)?|what\s+do\s+you\s+do|"
    r"b[aạ]n\s+(?:c[oó]\s+th[eể]\s+)?(?:l[aà]m|gi[uú]p|h[oỗ]\s+tr[oợ])\s+(?:[đd][uư][oợ]c\s+)?g[iì]|"
    r"gi[uú]p\s+(?:m[iì]nh|t[oô]i)\s+v[oớ]i|h[oỗ]\s+tr[oợ]\s+g[iì]\s+[đd][uư][oợ]c|"
    r"ban\s+(?:co\s+the\s+)?(?:lam|giup|ho\s+tro)\s+(?:duoc\s+)?gi|"
    r"ban\s+giup\s+gi\s+duoc)[!.,?~\s]*$",
    re.IGNORECASE,
)

THANKS_RE = re.compile(
    r"^(?:thanks?(?:\s+(?:a\s+lot|so\s+much|you))?|thank\s+you(?:\s+(?:so\s+much|very\s+much))?|thx|ty|tks|"
    r"cảm\s+ơn(?:\s+(?:bạn|shop|nhiều|rất\s+nhiều|bloub|nhé|nha|ạ))?|"
    r"cám\s+ơn(?:\s+(?:bạn|shop|nhiều|nhé|nha|ạ))?|"
    r"cam\s+on(?:\s+(?:ban|shop|nhieu))?|"
    r"ok(?:ay)?\s*(?:thanks?|cảm\s+ơn|cám\s+ơn)?|tuyệt\s+vời|rất\s+hữu\s+ích|great|awesome|nice)[!.,?~\s]*$",
    re.IGNORECASE,
)

GOODBYE_RE = re.compile(
    r"^(?:bye+|good\s*bye|see\s+you(?:\s+(?:later|soon))?|take\s+care|have\s+a\s+(?:good|nice|great)\s+day|"
    r"tạm\s+biệt|hẹn\s+gặp\s+lại|tam\s+biet|hen\s+gap\s+lai|bai+|pp)[!.,?~\s]*$",
    re.IGNORECASE,
)


@dataclass(frozen=True)
class ConversationalReply:
    intent: str
    answer: str
    suggestions: list[str]
    locale: str


def _resolve_social_locale(message: str, default_locale: str) -> str:
    if default_locale == "vi" or VI_WORD_RE.search(message):
        return "vi"
    return "en"


def match_conversational(
    message: str,
    *,
    channel: str,
    detected_locale: str,
) -> ConversationalReply | None:
    """Return a cheerful conversational reply if the turn is pure small-talk."""
    clean = re.sub(r"\s+", " ", (message or "").strip())
    if not clean or len(clean) > 120:
        return None

    lowered = clean.lower()
    if any(hint in lowered for hint in DOMAIN_INTENT_HINTS):
        return None

    locale = _resolve_social_locale(clean, detected_locale)
    is_admin = channel == "admin"

    if GREETING_RE.match(clean):
        if is_admin:
            if locale == "vi":
                return ConversationalReply(
                    intent="greeting",
                    locale="vi",
                    answer=(
                        "Xin chào! Rất vui được đồng hành cùng bạn hôm nay. "
                        "Mình là **Bloub — Nike Direct AI Copilot**. "
                        "Bạn muốn mình kiểm tra đơn hàng chờ xử lý, tồn kho SKU hay tra cứu quy trình SOP trước?"
                    ),
                    suggestions=[
                        "Tổng hợp đơn hàng chờ xử lý",
                        "Kiểm tra SKU sắp hết hàng",
                        "Tra cứu quy trình hoàn tiền SOP",
                    ],
                )
            return ConversationalReply(
                intent="greeting",
                locale="en",
                answer=(
                    "Hello! Nice to meet you! I'm **Bloub**, your Nike Direct AI Copilot. "
                    "How can I help with operations today — pending orders, SKU inventory, Customer 360, or an internal SOP?"
                ),
                suggestions=[
                    "Summarize pending orders",
                    "Check low-stock SKUs",
                    "Review refund SOP",
                ],
            )
        if locale == "vi":
            return ConversationalReply(
                intent="greeting",
                locale="vi",
                answer=(
                    "Xin chào! Rất vui được gặp bạn! "
                    "Mình là **Bloub**, linh vật trợ lý mua sắm của VietWear. "
                    "Hôm nay mình có thể giúp gì cho bạn — gợi ý giày Nike phù hợp, tư vấn chọn size hay kiểm tra đơn hàng?"
                ),
                suggestions=[
                    "Hướng dẫn chọn size giày Nike",
                    "Gợi ý giày chạy bộ nam",
                    "Kiểm tra tình trạng đơn hàng",
                    "Chính sách đổi trả 30 ngày",
                ],
            )
        return ConversationalReply(
            intent="greeting",
            locale="en",
            answer=(
                "Hello! Nice to meet you! "
                "I'm **Bloub**, your VietWear shopping assistant. "
                "How can I help you today — finding Nike shoes, picking the right size, or checking an order?"
            ),
            suggestions=[
                "Nike shoe size guide",
                "Recommend running shoes",
                "Track my order status",
                "30-day return policy",
            ],
        )

    if HOW_ARE_YOU_RE.match(clean):
        if is_admin:
            if locale == "vi":
                return ConversationalReply(
                    intent="how_are_you",
                    locale="vi",
                    answer=(
                        "Mình luôn tràn đầy năng lượng và sẵn sàng hỗ trợ vận hành! "
                        "Ngày làm việc của bạn thế nào? Bạn muốn mình tra cứu đơn hàng, tồn kho hay chỉ số nào ngay bây giờ?"
                    ),
                    suggestions=[
                        "Tổng hợp đơn hàng chờ xử lý",
                        "Kiểm tra SKU sắp hết hàng",
                    ],
                )
            return ConversationalReply(
                intent="how_are_you",
                locale="en",
                answer=(
                    "I'm doing great and ready to help keep operations running smoothly! "
                    "How's your shift going? What would you like to check first — orders, inventory, or SOPs?"
                ),
                suggestions=[
                    "Summarize pending orders",
                    "Check low-stock SKUs",
                ],
            )
        if locale == "vi":
            return ConversationalReply(
                intent="how_are_you",
                locale="vi",
                answer=(
                    "Mình rất khỏe và luôn sẵn sàng đồng hành cùng bạn! "
                    "Hôm nay của bạn thế nào? Bạn đang tìm một đôi Nike mới, cần đo size chuẩn hay muốn kiểm tra đơn hàng?"
                ),
                suggestions=[
                    "Hướng dẫn chọn size giày Nike",
                    "Gợi ý giày chạy bộ nam",
                ],
            )
        return ConversationalReply(
            intent="how_are_you",
            locale="en",
            answer=(
                "I'm doing wonderfully, thank you for asking! "
                "How is your day going? Are you shopping for a new pair of Nike kicks, looking for sizing advice, or checking an order?"
            ),
            suggestions=[
                "Nike shoe size guide",
                "Recommend running shoes",
            ],
        )

    if WHO_ARE_YOU_RE.match(clean):
        if is_admin:
            if locale == "vi":
                return ConversationalReply(
                    intent="who_are_you",
                    locale="vi",
                    answer=(
                        "Mình là **Bloub**, linh vật trợ lý vận hành **Nike Direct AI Copilot** của VietWear. "
                        "Mình giúp đội ngũ tra cứu nhanh đơn hàng, tồn kho SKU, hồ sơ Customer 360 và quy trình SOP nội bộ. "
                        "Bạn muốn mình hỗ trợ đầu việc nào ngay bây giờ?"
                    ),
                    suggestions=[
                        "Tổng hợp đơn hàng chờ xử lý",
                        "Tra cứu quy trình hoàn tiền SOP",
                    ],
                )
            return ConversationalReply(
                intent="who_are_you",
                locale="en",
                answer=(
                    "I'm **Bloub**, the VietWear mascot and your **Nike Direct AI Copilot**. "
                    "I help the operations team check orders, SKU inventory, Customer 360 profiles, and internal SOPs. "
                    "What can I look up for you?"
                ),
                suggestions=[
                    "Summarize pending orders",
                    "Review refund SOP",
                ],
            )
        if locale == "vi":
            return ConversationalReply(
                intent="who_are_you",
                locale="vi",
                answer=(
                    "Mình là **Bloub**, linh vật trợ lý mua sắm chính thức của **VietWear**! "
                    "Mình có thể giúp bạn chọn size giày Nike chuẩn xác, gợi ý mẫu phù hợp phong cách, giải đáp chính sách đổi trả và kiểm tra đơn hàng. "
                    "Bạn muốn bắt đầu từ đâu nào?"
                ),
                suggestions=[
                    "Hướng dẫn chọn size giày Nike",
                    "Gợi ý giày chạy bộ nam",
                    "Chính sách đổi trả 30 ngày",
                ],
            )
        return ConversationalReply(
            intent="who_are_you",
            locale="en",
            answer=(
                "I'm **Bloub**, the official VietWear mascot and shopping assistant! "
                "I can help you pick your Nike size, discover shoes and apparel, explain our 30-day return policy, and track your orders. "
                "Where would you like to start?"
            ),
            suggestions=[
                "Nike shoe size guide",
                "Recommend running shoes",
                "30-day return policy",
            ],
        )

    if CAPABILITIES_RE.match(clean):
        if is_admin:
            if locale == "vi":
                return ConversationalReply(
                    intent="capabilities",
                    locale="vi",
                    answer=(
                        "Rất sẵn lòng! Mình là **Bloub — Nike Direct AI Copilot**, hỗ trợ tra cứu dữ liệu trực tiếp:\n"
                        "- **Đơn hàng:** Đơn COD/VNPay, chờ xử lý, đơn hủy, tra cứu chi tiết đơn `#1`\n"
                        "- **Doanh thu & KPIs:** Doanh thu thuần, tổng đơn, AI HITL, CSAT\n"
                        "- **Sản phẩm & Kho:** Top sản phẩm bán chạy, cảnh báo SKU sắp hết hàng\n"
                        "- **Khách hàng:** Tổng số khách hàng, khách mới 30 ngày, top khách mua nhiều\n\n"
                        "Bạn muốn kiểm tra mục nào trước?"
                    ),
                    suggestions=[
                        "Đơn COD nào đang chờ xử lý?",
                        "Top sản phẩm bán chạy nhất",
                        "Có bao nhiêu khách hàng?",
                        "Doanh thu và đơn hủy",
                    ],
                )
            return ConversationalReply(
                intent="capabilities",
                locale="en",
                answer=(
                    "Happy to help! Here is what I can assist with:\n"
                    "- Order status & payment lookups\n"
                    "- Low-stock SKU inventory checks\n"
                    "- Customer 360 profiles & purchase history\n"
                    "- Internal SOPs for refunds, cancellations, and HITL approvals\n\n"
                    "Which one would you like to dive into?"
                ),
                suggestions=[
                    "Summarize pending orders",
                    "Check low-stock SKUs",
                    "Review refund SOP",
                ],
            )
        if locale == "vi":
            return ConversationalReply(
                intent="capabilities",
                locale="vi",
                answer=(
                    "Rất sẵn lòng đồng hành cùng bạn! Mình có thể giúp bạn:\n"
                    "- Tư vấn chọn size giày Nike theo chiều dài bàn chân (cm / EU / US)\n"
                    "- Gợi ý giày chạy bộ, tập luyện hoặc lifestyle phù hợp nhu cầu\n"
                    "- Kiểm tra trạng thái đơn hàng & mã ưu đãi\n"
                    "- Giải đáp chính sách giao hàng, bảo hành và đổi trả 30 ngày\n\n"
                    "Bạn muốn mình hỗ trợ nội dung nào trước?"
                ),
                suggestions=[
                    "Hướng dẫn chọn size giày Nike",
                    "Gợi ý giày chạy bộ nam",
                    "Chính sách đổi trả 30 ngày",
                ],
            )
        return ConversationalReply(
            intent="capabilities",
            locale="en",
            answer=(
                "I'd love to help! Here is what I can do for you:\n"
                "- Guide you to the right Nike shoe size (EU / US / cm)\n"
                "- Recommend running, training, or lifestyle sneakers\n"
                "- Check order status and store promotions\n"
                "- Answer shipping, warranty, and 30-day return questions\n\n"
                "What would you like to explore first?"
            ),
            suggestions=[
                "Nike shoe size guide",
                "Recommend running shoes",
                "30-day return policy",
            ],
        )

    if THANKS_RE.match(clean):
        if locale == "vi":
            return ConversationalReply(
                intent="thanks",
                locale="vi",
                answer=(
                    "Không có gì đâu! Rất vui vì đã giúp được bạn. "
                    "Nếu cần tư vấn thêm bất cứ điều gì, cứ nhắn cho mình bất cứ lúc nào nhé!"
                ),
                suggestions=[],
            )
        return ConversationalReply(
            intent="thanks",
            locale="en",
            answer=(
                "You're very welcome! I'm glad I could help. "
                "Is there anything else I can assist you with today?"
            ),
            suggestions=[],
        )

    if GOODBYE_RE.match(clean):
        if locale == "vi":
            return ConversationalReply(
                intent="goodbye",
                locale="vi",
                answer=(
                    "Tạm biệt bạn nhé! Chúc bạn một ngày thật tuyệt vời và tràn đầy năng lượng. "
                    "Hẹn gặp lại bạn tại VietWear bất cứ khi nào cần hỗ trợ!"
                ),
                suggestions=[],
            )
        return ConversationalReply(
            intent="goodbye",
            locale="en",
            answer=(
                "Goodbye! Wishing you a wonderful and energetic day ahead. "
                "Come back anytime — I'll be right here whenever you need a hand!"
            ),
            suggestions=[],
        )

    return None
