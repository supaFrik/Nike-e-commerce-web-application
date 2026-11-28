package vn.demo.nike.features.catalog.product.entity;

import jakarta.persistence.*;
import lombok.*;
import vn.demo.nike.shared.entity.BaseEntity;

@Getter
@Setter
@Builder
@Entity
@Table(name = "product_variants",
        uniqueConstraints = @UniqueConstraint(columnNames = {"color_id", "size"}))
@NoArgsConstructor
@AllArgsConstructor
public class ProductVariant extends BaseEntity {

    @Version
    @Column(name = "version", nullable = false)
    private Long version = 0L;

    @Column(length = 100)
    private String sku;

    @Column(name = "size", length = 50)
    private String size;

    @Column(name = "stock")
    private Integer stock = 0;

    @Column(name = "active")
    private Boolean active = Boolean.TRUE;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "color_id", nullable = false)
    private ProductColor color;


}
