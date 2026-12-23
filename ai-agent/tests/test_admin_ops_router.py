from app.orchestrator.admin_ops import detect_admin_ops_intent, format_admin_ops_reply


def test_detects_cod_orders_intent():
    intent = detect_admin_ops_intent("Còn bao nhiêu đơn cod")
    assert intent is not None
    assert intent.kind == "ORDER_STATS"
    assert intent.tool_name == "query_admin_orders"
    assert intent.tool_args["paymentMethod"] == "COD"
    assert intent.tool_args["activeOnly"] is True


def test_detects_pending_orders_intent():
    intent = detect_admin_ops_intent("Có bao nhiêu đơn đang chờ xử lý")
    assert intent is not None
    assert intent.kind == "ORDER_STATS"
    assert intent.tool_args["status"] == "PENDING_OR_PROCESSING"


def test_detects_revenue_kpi_intent():
    intent = detect_admin_ops_intent("Doanh thu hiện tại là bao nhiêu")
    assert intent is not None
    assert intent.kind == "REVENUE_KPI"
    assert intent.tool_name == "get_sales_analytics"


def test_detects_low_stock_intent():
    intent = detect_admin_ops_intent("Sản phẩm nào sắp hết hàng")
    assert intent is not None
    assert intent.kind == "LOW_STOCK"
    assert intent.tool_name == "get_low_stock_products"


def test_detects_order_id_lookup():
    intent = detect_admin_ops_intent("Kiểm tra đơn #11")
    assert intent is not None
    assert intent.kind == "ORDER_LOOKUP"
    assert intent.tool_name == "get_order_status"
    assert intent.tool_args == {"orderId": 11}


def test_formats_cod_orders_with_admin_links():
    intent = detect_admin_ops_intent("Còn bao nhiêu đơn cod")
    assert intent is not None
    reply, suggestions = format_admin_ops_reply(
        intent,
        {
            "totalMatching": 4,
            "totalAmountVnd": 12500000,
            "statusBreakdown": {"PROCESSING": 3, "PENDING_PAYMENT": 1},
            "orders": [
                {
                    "orderId": 11,
                    "orderCode": "#NK-000011",
                    "recipientName": "Nguyễn Văn A",
                    "status": "PENDING_PAYMENT",
                    "paymentMethod": "COD",
                    "total": 10315400,
                }
            ],
        },
        locale="vi",
    )
    assert "**4 đơn hàng**" in reply
    assert "12.500.000₫" in reply
    assert "/admin/order/11" in reply
    assert len(suggestions) == 3


def test_sop_question_with_hitl_does_not_route_to_revenue_kpi():
    from app.orchestrator.admin_ops import detect_admin_ops_intents

    assert detect_admin_ops_intents("What is the internal admin SOP for refunds and HITL approvals?") == []
    assert detect_admin_ops_intents("Tra cứu quy trình hoàn tiền SOP") == []
    # Explicit HITL queue count still routes to REVENUE_KPI
    hitl_intents = detect_admin_ops_intents("Có bao nhiêu yêu cầu HITL chờ duyệt?")
    assert any(i.kind == "REVENUE_KPI" for i in hitl_intents)


def test_formats_revenue_kpi_with_java_dto_fields():
    intent = detect_admin_ops_intent("Tóm tắt tình hình đơn hàng và doanh thu gần đây")
    assert intent is not None
    reply, _ = format_admin_ops_reply(
        intent,
        {
            "netRevenueVnd": 29007583,
            "totalOrders": 18,
            "hitlPending": 1,
            "fewLeftProducts": 2,
            "outOfStockProducts": 1,
            "csatPercent": 100.0,
            "totalFeedback": 9,
        },
        locale="vi",
    )
    assert "**1 yêu cầu**" in reply
    assert "**100.0%**" in reply
    assert "**3 SKU**" in reply


def test_admin_rag_fallback_surfaces_retrieved_sop_snippet():
    from app.orchestrator.agent import VietWearAgentOrchestrator

    ans = VietWearAgentOrchestrator._rag_fallback_answer(
        "en",
        "# VietWear Internal Operations SOP\n- Refunds >= 500,000 VND require MANAGER or ADMIN review.",
        "en/internal-sop.md",
        channel="admin",
    )
    assert "Refunds >= 500,000 VND" in ans
    assert "Source:" not in ans
    assert "Direct RAG retrieval mode" not in ans
