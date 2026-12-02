package vn.demo.nike.features.catalog.search.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.Repository;
import org.springframework.data.repository.query.Param;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.search.repository.projection.SearchProductProjection;

public interface ProductSearchRepository extends Repository<Product, Long> {
    @Query(value = """
    SELECT 
        p.id as id,
        p.name as name,
        p.price as price,
        p.salePrice as salePrice,
        c.name as categoryName,
        (
            SELECT MIN(pi.url)
            FROM ProductImage pi
            WHERE pi.color.product.id = p.id
            AND pi.isMainForColor = true
        ) as imageUrl
    FROM Product p
    JOIN p.category c
    WHERE 
        (:query IS NULL OR LOWER(p.name) LIKE LOWER(CONCAT('%', :query, '%')) ESCAPE '!'
         OR LOWER(c.name) LIKE LOWER(CONCAT('%', :query, '%')) ESCAPE '!'
         OR LOWER(p.type) LIKE LOWER(CONCAT('%', :query, '%')) ESCAPE '!')
    AND 
        (:category IS NULL OR LOWER(c.name) = LOWER(:category))
    AND
        p.productStatus IN (vn.demo.nike.features.catalog.product.enums.ProductStatus.ACTIVE, vn.demo.nike.features.catalog.product.enums.ProductStatus.FEW_LEFT)
    ORDER BY
        CASE WHEN :sort = 'price-low' THEN (CASE WHEN p.salePrice IS NOT NULL AND p.salePrice > 0 AND p.salePrice < p.price THEN p.salePrice ELSE p.price END) END ASC,
        CASE WHEN :sort = 'price-high' THEN (CASE WHEN p.salePrice IS NOT NULL AND p.salePrice > 0 AND p.salePrice < p.price THEN p.salePrice ELSE p.price END) END DESC,
        CASE WHEN :sort = 'featured' THEN (CASE WHEN p.salePrice IS NOT NULL AND p.salePrice > 0 AND p.salePrice < p.price THEN 1 ELSE 0 END) END DESC,
        p.createDate DESC,
        p.id DESC
""",
            countQuery = """
    SELECT COUNT(p.id)
    FROM Product p
    JOIN p.category c
    WHERE
        (:query IS NULL OR LOWER(p.name) LIKE LOWER(CONCAT('%', :query, '%')) ESCAPE '!'
         OR LOWER(c.name) LIKE LOWER(CONCAT('%', :query, '%')) ESCAPE '!'
         OR LOWER(p.type) LIKE LOWER(CONCAT('%', :query, '%')) ESCAPE '!')
    AND
        (:category IS NULL OR LOWER(c.name) = LOWER(:category))
    AND
        p.productStatus IN (vn.demo.nike.features.catalog.product.enums.ProductStatus.ACTIVE, vn.demo.nike.features.catalog.product.enums.ProductStatus.FEW_LEFT)
""")
    Page<SearchProductProjection> search(
            @Param("query") String query,
            @Param("category") String category,
            @Param("sort") String sort,
            Pageable pageable
    );
}
