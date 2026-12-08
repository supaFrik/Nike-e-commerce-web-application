import re

from app.orchestrator.conversational import match_conversational

EMOJI_RE = re.compile(
    "["
    "\U0001F300-\U0001F9FF"
    "\U00002600-\U000027BF"
    "]+",
    flags=re.UNICODE,
)


def test_storefront_english_greeting_cheerful_and_interactive():
    reply = match_conversational("hello", channel="storefront", detected_locale="en")
    assert reply is not None
    assert reply.intent == "greeting"
    assert reply.locale == "en"
    assert "nice to meet you" in reply.answer.lower()
    assert "how can i help" in reply.answer.lower()
    assert "bloub" in reply.answer.lower()
    assert len(reply.suggestions) >= 3
    assert not EMOJI_RE.search(reply.answer)


def test_storefront_vietnamese_greeting_cheerful_and_interactive():
    reply = match_conversational("Xin chào!", channel="storefront", detected_locale="vi")
    assert reply is not None
    assert reply.intent == "greeting"
    assert reply.locale == "vi"
    assert "rất vui được gặp bạn" in reply.answer.lower()
    assert "bloub" in reply.answer.lower()
    assert len(reply.suggestions) >= 3
    assert not EMOJI_RE.search(reply.answer)


def test_admin_greeting_tailored_for_ops():
    reply_en = match_conversational("hi", channel="admin", detected_locale="en")
    assert reply_en is not None
    assert "copilot" in reply_en.answer.lower()
    assert "operations" in reply_en.answer.lower()

    reply_vi = match_conversational("chào bạn", channel="admin", detected_locale="vi")
    assert reply_vi is not None
    assert "copilot" in reply_vi.answer.lower()
    assert "sku" in reply_vi.answer.lower()


def test_who_are_you_how_are_you_thanks_goodbye():
    who = match_conversational("who are you?", channel="storefront", detected_locale="en")
    assert who is not None and who.intent == "who_are_you" and "bloub" in who.answer.lower()

    how = match_conversational("bạn khỏe không?", channel="storefront", detected_locale="vi")
    assert how is not None and how.intent == "how_are_you"

    thanks = match_conversational("thank you so much", channel="storefront", detected_locale="en")
    assert thanks is not None and thanks.intent == "thanks" and "welcome" in thanks.answer.lower()

    bye = match_conversational("tạm biệt", channel="storefront", detected_locale="vi")
    assert bye is not None and bye.intent == "goodbye"


def test_mixed_domain_query_does_not_short_circuit():
    assert match_conversational("hello, hướng dẫn chọn size giày Nike", channel="storefront", detected_locale="vi") is None
    assert match_conversational("hi, check my order status", channel="storefront", detected_locale="en") is None
    assert match_conversational("hello, refund policy please", channel="storefront", detected_locale="en") is None
