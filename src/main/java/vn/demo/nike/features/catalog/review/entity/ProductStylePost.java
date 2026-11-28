package vn.demo.nike.features.catalog.review.entity;

import jakarta.persistence.*;
import lombok.*;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.review.enums.StylePostStatus;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.shared.entity.BaseEntity;

import java.time.LocalDateTime;

@Entity
@Table(name = "product_style_posts")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ProductStylePost extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    private String imageUrl;

    private String cloudinaryPublicId;

    private String socialHandle;

    @Enumerated(EnumType.STRING)
    private StylePostStatus status;

    private LocalDateTime reviewedAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "reviewed_by")
    private User reviewedBy;
}
