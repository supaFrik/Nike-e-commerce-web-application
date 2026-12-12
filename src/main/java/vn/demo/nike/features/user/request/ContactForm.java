package vn.demo.nike.features.user.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ContactForm {
    @NotBlank(message = "Vui lòng nhập họ tên.")
    @Size(max = 80, message = "Họ tên tối đa 80 ký tự.")
    private String name;

    @NotBlank(message = "Vui lòng nhập email.")
    @Email(message = "Email không hợp lệ.")
    @Size(max = 100, message = "Email tối đa 100 ký tự.")
    private String email;

    @Size(max = 60, message = "Chủ đề không hợp lệ.")
    private String topic = "GENERAL";

    @Size(max = 40, message = "Mã đơn hàng tối đa 40 ký tự.")
    private String orderCode;

    @NotBlank(message = "Vui lòng nhập nội dung cần hỗ trợ.")
    @Size(min = 10, max = 500, message = "Nội dung từ 10 đến 500 ký tự.")
    private String message;
}
