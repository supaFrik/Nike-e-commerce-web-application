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
