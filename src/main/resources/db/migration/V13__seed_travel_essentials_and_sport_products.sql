-- Seed Travel Essentials showcase products and missing Sport products (Yoga, Tennis, Skateboarding)
-- Idempotent by product name & unique SKU so re-runs/existing environments remain safe.

-- 1. Insert Products (10 Travel Essentials + 6 Sport products)
INSERT INTO products (create_date, update_date, name, description, type, category_id, product_status, price, sale_price)
SELECT NOW(6), NOW(6), v.name, v.description, v.type, v.category_id, 'ACTIVE', v.price, NULL
FROM (
    SELECT 'Nike Article Fleece' AS name, 'Women''s Oversized Jacket' AS description, 'Travel Essentials' AS type, 2 AS category_id, 3419000.00 AS price
    UNION ALL SELECT 'Nike Air Max 95 Big Bubble GORE-TEX', 'Men''s Winterized Shoes', 'Travel Essentials', 1, 5869000.00
    UNION ALL SELECT 'Nike 24.7 ImpossiblySoft Plush', 'Men''s Therma-FIT Jacket', 'Travel Essentials', 1, 5259000.00
    UNION ALL SELECT 'ACG Pegasus Trail GORE-TEX', 'Men''s Waterproof Trail-Running Shoes', 'Travel Essentials', 1, 4999000.00
    UNION ALL SELECT 'ACG Cloud Trekker', 'Men''s Full-Zip Hiking Jacket', 'Travel Essentials', 1, 4589000.00
    UNION ALL SELECT 'ACG Man''s Best Friend', 'Full-Zip Jacket', 'Travel Essentials', 4, 2759000.00
    UNION ALL SELECT 'Air Force 1 GORE-TEX Vibram', 'Men''s Waterproof Shoes', 'Travel Essentials', 1, 4999000.00
    UNION ALL SELECT 'ACG Lava Flow Ultralight', 'Women''s Therma-FIT ADV Down Jacket', 'Travel Essentials', 2, 9189000.00
    UNION ALL SELECT 'ACG Lava Loft', 'Women''s Therma-FIT Trail Running Jacket', 'Travel Essentials', 2, 6639000.00
    UNION ALL SELECT 'Nike N.A.C. Dri-FIT Woven Jacket', 'Men''s N.A.C. Dri-FIT Oversized Full-Zip Woven Jacket', 'Travel Essentials', 1, 2299000.00
    UNION ALL SELECT 'Nike Studio Fleece Yoga Pullover', 'Women''s Studio Fleece Layer', 'Yoga', 2, 2199000.00
    UNION ALL SELECT 'Nike Yoga Luxe Flow', 'Women''s Yoga Essentials', 'Yoga', 2, 2499000.00
    UNION ALL SELECT 'NikeCourt Vapor Pro Tennis', 'Unisex Hard Court Tennis Shoes', 'Tennis Shoes', 4, 3599000.00
    UNION ALL SELECT 'Nike Advantage Tennis Polo', 'Men''s Dri-FIT Court Polo', 'Tennis', 1, 1899000.00
    UNION ALL SELECT 'Nike SB Dunk Low Pro', 'Skateboarding Shoes', 'Skateboarding Shoes', 4, 3299000.00
    UNION ALL SELECT 'Nike SB Chron 2 Skateboarding', 'Men''s Skateboarding Shoes', 'Skateboarding Shoes', 1, 2199000.00
) v
WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.name = v.name);

-- 2. Insert Default Colorway for each seeded product
INSERT INTO product_colors (create_date, update_date, color_name, hex_code, display_order, product_id)
SELECT NOW(6), NOW(6), v.color_name, v.hex_code, 0, p.id
FROM (
    SELECT 'Nike Article Fleece' AS name, 'Earth Brown' AS color_name, '#5C3A21' AS hex_code
    UNION ALL SELECT 'Nike Air Max 95 Big Bubble GORE-TEX', 'Obsidian Crimson', '#1E293B'
    UNION ALL SELECT 'Nike 24.7 ImpossiblySoft Plush', 'Olive Khaki', '#4B4A37'
    UNION ALL SELECT 'ACG Pegasus Trail GORE-TEX', 'Slate Ash', '#475569'
    UNION ALL SELECT 'ACG Cloud Trekker', 'Charcoal Black', '#1F2937'
    UNION ALL SELECT 'ACG Man''s Best Friend', 'Midnight Multi', '#111111'
    UNION ALL SELECT 'Air Force 1 GORE-TEX Vibram', 'Triple Black', '#111111'
    UNION ALL SELECT 'ACG Lava Flow Ultralight', 'Canyon Rust', '#7C2D12'
    UNION ALL SELECT 'ACG Lava Loft', 'Alpine Slate', '#334155'
    UNION ALL SELECT 'Nike N.A.C. Dri-FIT Woven Jacket', 'Deep Navy', '#1E3A8A'
    UNION ALL SELECT 'Nike Studio Fleece Yoga Pullover', 'Heather Grey', '#9CA3AF'
    UNION ALL SELECT 'Nike Yoga Luxe Flow', 'Soft Sage', '#6B7280'
    UNION ALL SELECT 'NikeCourt Vapor Pro Tennis', 'Court White', '#F3F4F6'
    UNION ALL SELECT 'Nike Advantage Tennis Polo', 'Ice Blue', '#93C5FD'
    UNION ALL SELECT 'Nike SB Dunk Low Pro', 'Panda Black', '#111111'
    UNION ALL SELECT 'Nike SB Chron 2 Skateboarding', 'Street Gum', '#374151'
) v
JOIN products p ON p.name = v.name
WHERE NOT EXISTS (SELECT 1 FROM product_colors pc WHERE pc.product_id = p.id);

-- 3. Insert Main Image for each colorway
INSERT INTO product_images (create_date, update_date, url, provider_public_id, title, alt_text, is_main, order_index, color_id)
SELECT NOW(6), NOW(6), v.img_url, v.public_id, p.name, p.name, b'1', 0, pc.id
FROM (
    SELECT 'Nike Article Fleece' AS name, '/images/nike-official/travel/travel-1.png' AS img_url, 'nike-official-travel-1' AS public_id
    UNION ALL SELECT 'Nike Air Max 95 Big Bubble GORE-TEX', '/images/nike-official/travel/travel-2.png', 'nike-official-travel-2'
    UNION ALL SELECT 'Nike 24.7 ImpossiblySoft Plush', '/images/nike-official/travel/travel-3.png', 'nike-official-travel-3'
    UNION ALL SELECT 'ACG Pegasus Trail GORE-TEX', '/images/nike-official/travel/travel-4.png', 'nike-official-travel-4'
    UNION ALL SELECT 'ACG Cloud Trekker', '/images/nike-official/travel/travel-5.png', 'nike-official-travel-5'
    UNION ALL SELECT 'ACG Man''s Best Friend', '/images/nike-official/travel/travel-6.png', 'nike-official-travel-6'
    UNION ALL SELECT 'Air Force 1 GORE-TEX Vibram', '/images/nike-official/travel/travel-7.png', 'nike-official-travel-7'
    UNION ALL SELECT 'ACG Lava Flow Ultralight', '/images/nike-official/travel/travel-8.png', 'nike-official-travel-8'
    UNION ALL SELECT 'ACG Lava Loft', '/images/nike-official/travel/travel-9.png', 'nike-official-travel-9'
    UNION ALL SELECT 'Nike N.A.C. Dri-FIT Woven Jacket', '/images/nike-official/travel/travel-10.png', 'nike-official-travel-10'
    UNION ALL SELECT 'Nike Studio Fleece Yoga Pullover', '/images/nike-official/spotlight/02-studio-fleece.png', 'nike-official-yoga-1'
    UNION ALL SELECT 'Nike Yoga Luxe Flow', '/images/nike-official/sport/sport-yoga.png', 'nike-official-yoga-2'
    UNION ALL SELECT 'NikeCourt Vapor Pro Tennis', '/images/nike-official/spotlight/11-tennis-shoes.png', 'nike-official-tennis-1'
    UNION ALL SELECT 'Nike Advantage Tennis Polo', '/images/nike-official/spotlight/01-golf-polo.png', 'nike-official-tennis-2'
    UNION ALL SELECT 'Nike SB Dunk Low Pro', '/images/nike-official/spotlight/05-dunk.png', 'nike-official-skate-1'
    UNION ALL SELECT 'Nike SB Chron 2 Skateboarding', '/images/nike-official/sport/sport-skateboarding.png', 'nike-official-skate-2'
) v
JOIN products p ON p.name = v.name
JOIN product_colors pc ON pc.product_id = p.id AND pc.display_order = 0
WHERE NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.color_id = pc.id);

-- 4. Insert Purchasable Stock Variants (S, M, L for apparel/yoga/polo; 40, 41, 42 for shoes)
INSERT INTO product_variants (create_date, update_date, sku, size, stock, active, color_id, version)
SELECT NOW(6), NOW(6), CONCAT('VW-V13-', p.id, '-', sz.size), sz.size, 25, b'1', pc.id, 0
FROM products p
JOIN product_colors pc ON pc.product_id = p.id AND pc.display_order = 0
JOIN (
    SELECT 'Nike Article Fleece' AS name, 'S' AS size UNION ALL SELECT 'Nike Article Fleece', 'M' UNION ALL SELECT 'Nike Article Fleece', 'L'
    UNION ALL SELECT 'Nike Air Max 95 Big Bubble GORE-TEX', '40' UNION ALL SELECT 'Nike Air Max 95 Big Bubble GORE-TEX', '41' UNION ALL SELECT 'Nike Air Max 95 Big Bubble GORE-TEX', '42'
    UNION ALL SELECT 'Nike 24.7 ImpossiblySoft Plush', 'S' UNION ALL SELECT 'Nike 24.7 ImpossiblySoft Plush', 'M' UNION ALL SELECT 'Nike 24.7 ImpossiblySoft Plush', 'L'
    UNION ALL SELECT 'ACG Pegasus Trail GORE-TEX', '40' UNION ALL SELECT 'ACG Pegasus Trail GORE-TEX', '41' UNION ALL SELECT 'ACG Pegasus Trail GORE-TEX', '42'
    UNION ALL SELECT 'ACG Cloud Trekker', 'M' UNION ALL SELECT 'ACG Cloud Trekker', 'L' UNION ALL SELECT 'ACG Cloud Trekker', 'XL'
    UNION ALL SELECT 'ACG Man''s Best Friend', 'S' UNION ALL SELECT 'ACG Man''s Best Friend', 'M' UNION ALL SELECT 'ACG Man''s Best Friend', 'L'
    UNION ALL SELECT 'Air Force 1 GORE-TEX Vibram', '40' UNION ALL SELECT 'Air Force 1 GORE-TEX Vibram', '41' UNION ALL SELECT 'Air Force 1 GORE-TEX Vibram', '42'
    UNION ALL SELECT 'ACG Lava Flow Ultralight', 'S' UNION ALL SELECT 'ACG Lava Flow Ultralight', 'M' UNION ALL SELECT 'ACG Lava Flow Ultralight', 'L'
    UNION ALL SELECT 'ACG Lava Loft', 'S' UNION ALL SELECT 'ACG Lava Loft', 'M' UNION ALL SELECT 'ACG Lava Loft', 'L'
    UNION ALL SELECT 'Nike N.A.C. Dri-FIT Woven Jacket', 'M' UNION ALL SELECT 'Nike N.A.C. Dri-FIT Woven Jacket', 'L' UNION ALL SELECT 'Nike N.A.C. Dri-FIT Woven Jacket', 'XL'
    UNION ALL SELECT 'Nike Studio Fleece Yoga Pullover', 'S' UNION ALL SELECT 'Nike Studio Fleece Yoga Pullover', 'M' UNION ALL SELECT 'Nike Studio Fleece Yoga Pullover', 'L'
    UNION ALL SELECT 'Nike Yoga Luxe Flow', 'S' UNION ALL SELECT 'Nike Yoga Luxe Flow', 'M' UNION ALL SELECT 'Nike Yoga Luxe Flow', 'L'
    UNION ALL SELECT 'NikeCourt Vapor Pro Tennis', '40' UNION ALL SELECT 'NikeCourt Vapor Pro Tennis', '41' UNION ALL SELECT 'NikeCourt Vapor Pro Tennis', '42'
    UNION ALL SELECT 'Nike Advantage Tennis Polo', 'M' UNION ALL SELECT 'Nike Advantage Tennis Polo', 'L' UNION ALL SELECT 'Nike Advantage Tennis Polo', 'XL'
    UNION ALL SELECT 'Nike SB Dunk Low Pro', '40' UNION ALL SELECT 'Nike SB Dunk Low Pro', '41' UNION ALL SELECT 'Nike SB Dunk Low Pro', '42'
    UNION ALL SELECT 'Nike SB Chron 2 Skateboarding', '40' UNION ALL SELECT 'Nike SB Chron 2 Skateboarding', '41' UNION ALL SELECT 'Nike SB Chron 2 Skateboarding', '42'
) sz ON sz.name = p.name
WHERE NOT EXISTS (SELECT 1 FROM product_variants pv WHERE pv.sku = CONCAT('VW-V13-', p.id, '-', sz.size));
