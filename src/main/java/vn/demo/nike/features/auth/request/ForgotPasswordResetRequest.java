package vn.demo.nike.features.auth.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

public record ForgotPasswordResetRequest(
        @NotBlank(message = "Email không được để trống")
        @Email(message = "Email không hợp lệ")
        String email,

        @NotBlank(message = "Vui lòng nhập mã xác nhận")
        @Pattern(regexp = "^\\d{8}$", message = "Mã xác nhận phải gồm đúng 8 chữ số")
        String verificationCode,

        @NotBlank(message = "Mật khẩu mới không được để trống")
        @Pattern(
                regexp = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)\\S{8,72}$",
                message = "Mật khẩu phải từ 8 ký tự, gồm chữ hoa, chữ thường và số"
        )
        String newPassword
) {
}
