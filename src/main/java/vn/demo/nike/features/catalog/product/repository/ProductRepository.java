package vn.demo.nike.features.catalog.product.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.dto.request.ProductListItemView;

import java.util.List;
import java.util.Optional;

@Repository
public interface ProductRepository extends JpaRepository<Product, Long>, JpaSpecificationExecutor<Product> {
    @EntityGraph(attributePaths = {"category"})
    Optional<Product> findDetailById(Long id);

    @EntityGraph(attributePaths = {"category", "colors"})
    Optional<Product> findWithMatrixById(Long id);

    @Query(value = """
                SELECT new vn.demo.nike.features.catalog.product.dto.request.ProductListItemView(
                    p.id,
                    p.name,
                    p.price,
                    p.salePrice,
                    CASE
                        WHEN p.salePrice IS NOT NULL AND p.salePrice > 0
                        THEN true
                        ELSE false
                    END,
                    p.productStatus,
                    p.type,
                    COALESCE(c.name, 'Uncategorized'),
                    (
                        SELECT MIN(pi.url)
                        FROM ProductImage pi
                        WHERE pi.color.product.id = p.id
                        AND pi.isMainForColor = true
                    ),
                    SIZE(p.colors)
                )
                FROM Product p
                LEFT JOIN p.category c
                WHERE (:categoryId IS NULL OR c.id = :categoryId)
                AND p.productStatus IN (vn.demo.nike.features.catalog.product.enums.ProductStatus.ACTIVE, vn.demo.nike.features.catalog.product.enums.ProductStatus.FEW_LEFT)
            """,
            countQuery = """
                SELECT COUNT(p)
                FROM Product p
                LEFT JOIN p.category c
                WHERE (:categoryId IS NULL OR c.id = :categoryId)
                AND p.productStatus IN (vn.demo.nike.features.catalog.product.enums.ProductStatus.ACTIVE, vn.demo.nike.features.catalog.product.enums.ProductStatus.FEW_LEFT)
            """)
    Page<ProductListItemView> findProductList(@Param("categoryId") Long categoryId, Pageable pageable);

    @Query(value = """
                SELECT new vn.demo.nike.features.catalog.product.dto.request.ProductListItemView(
                    p.id,
                    p.name,
                    p.price,
                    p.salePrice,
                    CASE
                        WHEN p.salePrice IS NOT NULL AND p.salePrice > 0
                        THEN true
                        ELSE false
                    END,
                    p.productStatus,
                    p.type,
                    COALESCE(c.name, 'Uncategorized'),
                    (
                        SELECT MIN(pi.url)
                        FROM ProductImage pi
                        WHERE pi.color.product.id = p.id
                        AND pi.isMainForColor = true
                    ),
                    SIZE(p.colors)
                )
                FROM Product p
                LEFT JOIN p.category c
                WHERE (:type IS NULL OR LOWER(p.type) = LOWER(:type) OR LOWER(p.type) LIKE CONCAT('%', LOWER(:type), '%'))
                AND p.productStatus IN (vn.demo.nike.features.catalog.product.enums.ProductStatus.ACTIVE, vn.demo.nike.features.catalog.product.enums.ProductStatus.FEW_LEFT)
            """,
            countQuery = """
                SELECT COUNT(p)
                FROM Product p
                WHERE (:type IS NULL OR LOWER(p.type) = LOWER(:type) OR LOWER(p.type) LIKE CONCAT('%', LOWER(:type), '%'))
                AND p.productStatus IN (vn.demo.nike.features.catalog.product.enums.ProductStatus.ACTIVE, vn.demo.nike.features.catalog.product.enums.ProductStatus.FEW_LEFT)
            """)
    Page<ProductListItemView> findProductListByType(@Param("type") String type, Pageable pageable);

    @EntityGraph(attributePaths = {"colors", "category"})
    List<Product> findWithColorsAndImagesByIdIn(List<Long> ids);

    @Query("""
            SELECT DISTINCT pv.size
            FROM ProductVariant pv
            JOIN pv.color pc
            JOIN pc.product p
            WHERE pv.active = true
            AND pv.stock > 0
            AND p.productStatus IN (vn.demo.nike.features.catalog.product.enums.ProductStatus.ACTIVE, vn.demo.nike.features.catalog.product.enums.ProductStatus.FEW_LEFT)
            ORDER BY pv.size ASC
            """)
    List<String> findDistinctAvailableSizes();

    @Query("""
            SELECT COUNT(DISTINCT p.id)
            FROM Product p
            JOIN p.colors c
            JOIN c.variants v
            WHERE v.stock > 0
            AND v.stock <= :threshold
            """)
    long countLowStockProducts(@Param("threshold") int threshold);

    List<Product> findAllByCategoryIdOrderByNameAsc(Long categoryId);

    List<Product> findAllByCategoryIdNotOrderByNameAsc(Long categoryId);

    List<Product> findTop100ByCategoryIdOrderByNameAsc(Long categoryId);

    List<Product> findTop100ByCategoryIdNotOrderByNameAsc(Long categoryId);
}
