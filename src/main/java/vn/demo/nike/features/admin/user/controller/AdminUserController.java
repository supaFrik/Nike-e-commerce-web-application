package vn.demo.nike.features.admin.user.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import vn.demo.nike.features.admin.user.dto.response.AdminUserListItemResponse;
import vn.demo.nike.features.admin.user.service.AdminUserService;
import vn.demo.nike.features.user.enums.Role;

import java.util.List;

@RestController
@RequiredArgsConstructor
@RequestMapping("/admin/api/users")
public class AdminUserController {

    private final AdminUserService adminUserService;

    @GetMapping
    public ResponseEntity<List<AdminUserListItemResponse>> listUsers() {
        return ResponseEntity.ok(adminUserService.listUsers());
    }

    @GetMapping("/{userId}")
    public ResponseEntity<AdminUserListItemResponse> getUser(@PathVariable Long userId) {
        return ResponseEntity.ok(adminUserService.getUser(userId));
    }

    @PatchMapping("/{userId}/toggle-lock")
    public ResponseEntity<AdminUserListItemResponse> toggleLock(@PathVariable Long userId) {
        return ResponseEntity.ok(adminUserService.toggleLockUser(userId));
    }

    @PatchMapping("/{userId}/role")
    public ResponseEntity<AdminUserListItemResponse> updateRole(
            @PathVariable Long userId,
            @RequestParam("role") Role role
    ) {
        return ResponseEntity.ok(adminUserService.updateUserRole(userId, role));
    }
}
