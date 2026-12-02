package vn.demo.nike.features.auth.request;

import jakarta.validation.constraints.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.springframework.format.annotation.DateTimeFormat;

import java.io.Serializable;
import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class SignupForm implements Serializable {
    private static final long serialVersionUID = 1L;

    @NotBlank(message = "Vui lòng nhập tên")
    @Size(max = 50, message = "Tên tối đa 50 ký tự")
    private String firstName;

    @NotBlank(message = "Vui lòng nhập họ")
    @Size(max = 50, message = "Họ tối đa 50 ký tự")
    private String lastName;

    @NotBlank(message = "Email không được để trống")
    @Email(message = "Email không hợp lệ")
    private String email;

    @NotBlank(message = "Mật khẩu không được để trống")
    @Pattern(
            regexp = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)\\S{8,72}$",
            message = "Mật khẩu phải từ 8 ký tự, gồm chữ hoa, chữ thường và số"
    )
    private String password;

    @NotNull(message = "Vui lòng chọn ngày sinh")
    @Past(message = "Ngày sinh không hợp lệ")
    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate dateOfBirth;

    @NotBlank(message = "Vui lòng nhập mã xác nhận")
    @Pattern(regexp = "^\\d{8}$", message = "Mã xác nhận phải gồm đúng 8 chữ số")
    private String verificationCode;

    @AssertTrue(message = "Bạn cần đồng ý với Chính sách bảo mật và Điều khoản sử dụng")
    private boolean termsAccepted;
}
