package vn.demo.nike.features.catalog.review.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import vn.demo.nike.features.catalog.review.entity.ProductStylePost;
import vn.demo.nike.features.catalog.review.enums.StylePostStatus;

import java.time.LocalDateTime;

@Getter
@AllArgsConstructor
@NoArgsConstructor
public class StylePostResponse {
    Long id;
    String imageUrl;
    String socialHandle;
    StylePostStatus status;
    LocalDateTime createDateTime;

    public static StylePostResponse fromEntity(ProductStylePost post) {
        if (post == null) return null;
        return new StylePostResponse(
                post.getId(),
                post.getImageUrl(),
                post.getSocialHandle(),
                post.getStatus(),
                post.getCreateDate()
        );
    }
}
