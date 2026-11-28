package vn.demo.nike.features.catalog.review.repository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import vn.demo.nike.features.catalog.review.entity.ProductStylePost;
import vn.demo.nike.features.catalog.review.enums.StylePostStatus;

import java.util.List;

public interface ProductStylePostRepository extends JpaRepository<ProductStylePost, Long> {
    List<ProductStylePost> findByProductIdAndStatusOrderByCreateDateDesc(Long id, StylePostStatus status);

    Page<ProductStylePost> findByStatus(StylePostStatus status, Pageable pageable);

    Long countByStatus(StylePostStatus status);
}
