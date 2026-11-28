package vn.demo.nike.features.admin.user.dto.response;

import vn.demo.nike.features.user.enums.Role;
import java.math.BigDecimal;

public record AdminUserListItemResponse(
        Long id,
        String username,
        String email,
        Role role,
        Boolean locked,
        Boolean enabled,
        String createdAtLabel,
        long orderCount,
        BigDecimal totalSpent
) {}
