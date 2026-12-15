-- Set all product prices to 5,000 VND (both local and production, outside Flyway)
-- Usage (Docker local):
--   docker exec -i nikeecommercewebapplication-mysql-db-1 mysql -u nike_app -p nike_store < scripts/set-all-products-5000.sql
-- Usage (Production):
--   mysql -h <HOST> -u <USER> -p <DB_NAME> < scripts/set-all-products-5000.sql

UPDATE products
SET price = 5000.00,
    sale_price = NULL;

SELECT COUNT(*) AS updated_products,
       MIN(price) AS min_price,
       MAX(price) AS max_price
FROM products;
