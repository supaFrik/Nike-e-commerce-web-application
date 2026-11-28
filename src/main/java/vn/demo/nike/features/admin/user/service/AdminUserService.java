package vn.demo.nike.features.admin.user.service;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.admin.user.dto.response.AdminUserListItemResponse;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.enums.Role;
import vn.demo.nike.features.user.repository.UserRepository;

import java.math.BigDecimal;
import java.time.format.DateTimeFormatter;
import java.util.List;

@Service
@RequiredArgsConstructor
public class AdminUserService {

    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private final UserRepository userRepository;
    private final OrderRepository orderRepository;

    @Transactional(readOnly = true)
    public List<AdminUserListItemResponse> listUsers() {
        return userRepository.findAll(Sort.by(Sort.Direction.DESC, "createDate")).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public AdminUserListItemResponse getUser(Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy người dùng #" + userId));
        return toResponse(user);
    }

    @Transactional
    public AdminUserListItemResponse toggleLockUser(Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy người dùng #" + userId));

        boolean currentLocked = Boolean.TRUE.equals(user.getLocked());
        user.setLocked(!currentLocked);
        User saved = userRepository.save(user);

        return toResponse(saved);
    }

    @Transactional
    public AdminUserListItemResponse updateUserRole(Long userId, Role newRole) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy người dùng #" + userId));

        user.setRole(newRole);
        User saved = userRepository.save(user);

        return toResponse(saved);
    }

    private AdminUserListItemResponse toResponse(User user) {
        String createdStr = user.getCreateDate() != null ? user.getCreateDate().format(DATE_FORMATTER) : "";
        long orderCount = orderRepository.countByUser_Id(user.getId());
        BigDecimal totalSpent = orderRepository.sumTotalSpentByUserId(user.getId());

        return new AdminUserListItemResponse(
                user.getId(),
                user.getUsername(),
                user.getEmail(),
                user.getRole(),
                Boolean.TRUE.equals(user.getLocked()),
                Boolean.TRUE.equals(user.getEnabled()),
                createdStr,
                orderCount,
                totalSpent != null ? totalSpent : BigDecimal.ZERO
        );
    }
}
