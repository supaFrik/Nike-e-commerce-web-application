-- V15: Seed default active in-stock variants for any product_colors row missing product_variants
-- Fixes colorways showing "Hết hàng" on ACTIVE ("Mới ra mắt") products.

INSERT INTO product_variants (create_date, update_date, sku, size, stock, active, color_id, version)
SELECT NOW(6), NOW(6),
       CONCAT('VW-V15-', pc.id, '-', sz.code),
       sz.size_label,
       25,
       b'1',
       pc.id,
       0
FROM product_colors pc
JOIN products p ON pc.product_id = p.id
JOIN (
    SELECT '40' AS code, 'EU 40' AS size_label, 1 AS is_shoe
    UNION ALL SELECT '41', 'EU 41', 1
    UNION ALL SELECT '42', 'EU 42', 1
    UNION ALL SELECT '43', 'EU 43', 1
    UNION ALL SELECT 'S', 'S', 0
    UNION ALL SELECT 'M', 'M', 0
    UNION ALL SELECT 'L', 'L', 0
    UNION ALL SELECT 'XL', 'XL', 0
) sz ON (
    (
        LOWER(CONCAT(p.name, ' ', p.description, ' ', p.type)) REGEXP 'shoe|boot|sandal|slide|jordan|air|dunk|pegasus|vomero|mercurial|cortez|blazer|metcon|shox|waffle|kobe|lebron|sabrina|tatum|giannis|caitlin|ja |mule'
        AND sz.is_shoe = 1
    )
    OR
    (
        NOT (LOWER(CONCAT(p.name, ' ', p.description, ' ', p.type)) REGEXP 'shoe|boot|sandal|slide|jordan|air|dunk|pegasus|vomero|mercurial|cortez|blazer|metcon|shox|waffle|kobe|lebron|sabrina|tatum|giannis|caitlin|ja |mule')
        AND sz.is_shoe = 0
    )
)
WHERE NOT EXISTS (
    SELECT 1 FROM product_variants pv WHERE pv.color_id = pc.id
)
AND NOT EXISTS (
    SELECT 1 FROM product_variants pv2 WHERE pv2.sku = CONCAT('VW-V15-', pc.id, '-', sz.code)
);
