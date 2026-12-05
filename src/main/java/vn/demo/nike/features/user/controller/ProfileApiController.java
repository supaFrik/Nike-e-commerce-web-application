package vn.demo.nike.features.user.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import vn.demo.nike.features.user.entity.Address;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.AddressRepository;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.features.user.request.CurrentUserProvider;

import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/profile")
@RequiredArgsConstructor
public class ProfileApiController {

    private final CurrentUserProvider currentUserProvider;
    private final UserRepository userRepository;
    private final AddressRepository addressRepository;
    private final PasswordEncoder passwordEncoder;

    @PostMapping("/details")
    public ResponseEntity<Map<String, Object>> updateDetails(@RequestBody Map<String, String> payload) {
        Long userId = currentUserProvider.getCurrentUserId();
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalStateException("Authenticated user not found"));

        String firstName = trimToNull(payload.get("firstName"));
        String lastName = trimToNull(payload.get("lastName"));
        String dobRaw = trimToNull(payload.get("dateOfBirth"));

        if (firstName == null || lastName == null) {
            return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "message", "Vui lòng nhập đầy đủ Họ và Tên."
            ));
        }

        if (dobRaw != null) {
            try {
                LocalDate dob = LocalDate.parse(dobRaw);
                if (dob.isAfter(LocalDate.now())) {
                    return ResponseEntity.badRequest().body(Map.of(
                            "success", false,
                            "message", "Ngày sinh không hợp lệ."
                    ));
                }
                user.setDateOfBirth(dob);
            } catch (DateTimeParseException ex) {
                return ResponseEntity.badRequest().body(Map.of(
                        "success", false,
                        "message", "Định dạng ngày sinh không hợp lệ (YYYY-MM-DD)."
                ));
            }
        } else {
            user.setDateOfBirth(null);
        }

        user.setFirstName(firstName);
        user.setLastName(lastName);
        userRepository.save(user);

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("success", true);
        body.put("message", "Đã cập nhật thông tin tài khoản thành công.");
        body.put("displayName", user.getDisplayName());
        return ResponseEntity.ok(body);
    }

    @PostMapping("/address")
    public ResponseEntity<Map<String, Object>> updateAddress(@RequestBody Map<String, String> payload) {
        Long userId = currentUserProvider.getCurrentUserId();
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalStateException("Authenticated user not found"));

        String recipientName = trimToNull(payload.get("recipientName"));
        String phone = trimToNull(payload.get("phone"));
        String line1 = trimToNull(payload.get("line1"));
        String line2 = trimToNull(payload.get("line2"));
        String city = trimToNull(payload.get("city"));
        String province = trimToNull(payload.get("province"));
        String postalCode = trimToNull(payload.get("postalCode"));

        if (recipientName == null || phone == null || line1 == null || city == null) {
            return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "message", "Vui lòng nhập Người nhận, Số điện thoại, Địa chỉ và Thành phố."
            ));
        }

        Address address = addressRepository.findByUser_IdAndPrimaryAddressTrue(userId)
                .orElseGet(() -> Address.builder().user(user).primaryAddress(true).build());

        address.setRecipientName(recipientName);
        address.setPhone(phone);
        address.setLine1(line1);
        address.setLine2(line2);
        address.setCity(city);
        address.setProvince(province);
        address.setPostalCode(postalCode);
        address.setCountry("Việt Nam");
        address.setPrimaryAddress(true);

        addressRepository.save(address);

        return ResponseEntity.ok(Map.of(
                "success", true,
                "message", "Đã lưu địa chỉ giao hàng mặc định."
        ));
    }

    @PostMapping("/password")
    public ResponseEntity<Map<String, Object>> updatePassword(@RequestBody Map<String, String> payload) {
        Long userId = currentUserProvider.getCurrentUserId();
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalStateException("Authenticated user not found"));

        String currentPassword = payload.getOrDefault("currentPassword", "");
        String newPassword = payload.getOrDefault("newPassword", "");
        String confirmPassword = payload.getOrDefault("confirmPassword", "");

        if (!passwordEncoder.matches(currentPassword, user.getPassword())) {
            return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "message", "Mật khẩu hiện tại không chính xác."
            ));
        }

        if (newPassword.length() < 8) {
            return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "message", "Mật khẩu mới phải có ít nhất 8 ký tự."
            ));
        }

        if (!newPassword.equals(confirmPassword)) {
            return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "message", "Xác nhận mật khẩu mới không khớp."
            ));
        }

        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);

        return ResponseEntity.ok(Map.of(
                "success", true,
                "message", "Đã đổi mật khẩu thành công."
        ));
    }

    private String trimToNull(String value) {
        if (value == null) return null;
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
