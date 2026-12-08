-- Fix UTF-8 mojibake in legacy seeded orders (#3-#6)
UPDATE orders
SET shipping_city = 'TP. Hồ Chí Minh'
WHERE shipping_city LIKE '%Há»“%' OR shipping_city LIKE '%ChÃ%';

UPDATE orders
SET shipping_province = 'Quận 1'
WHERE shipping_province LIKE '%Quáº%';
