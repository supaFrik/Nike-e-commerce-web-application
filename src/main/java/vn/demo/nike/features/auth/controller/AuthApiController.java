package vn.demo.nike.features.auth.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import vn.demo.nike.features.auth.dto.AvailabilityResponse;
import vn.demo.nike.features.auth.dto.EmailLookupResponse;
import vn.demo.nike.features.auth.dto.MessageResponse;
import vn.demo.nike.features.auth.request.ForgotPasswordResetRequest;
import vn.demo.nike.features.auth.request.SignUpVerificationRequest;
import vn.demo.nike.features.auth.service.AuthSessionService;
import vn.demo.nike.features.auth.service.SignUpVerificationService;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.UserRepository;

@RestController
@RequiredArgsConstructor
public class AuthApiController {

    private final UserRepository userRepository;
    private final SignUpVerificationService signUpVerificationService;
    private final PasswordEncoder passwordEncoder;
    private final AuthSessionService authSessionService;

    @PostMapping("/api/auth/lookup")
    public ResponseEntity<EmailLookupResponse> lookupEmail(
            @Valid @RequestBody SignUpVerificationRequest request
    ) {
        String email = request.email().trim().toLowerCase();
        return ResponseEntity.ok(new EmailLookupResponse(userRepository.existsByEmail(email)));
    }

    @PostMapping({
            "/api/v1/auth/verification-codes",
            "/api/auth/signup-verification-code"
    })
    public ResponseEntity<MessageResponse> sendVerificationCode(
            @Valid @RequestBody SignUpVerificationRequest request
    ) {
        String email = request.email().trim().toLowerCase();
        if (!userRepository.existsByEmail(email)) {
            signUpVerificationService.sendCode(email);
        }
        return ResponseEntity.ok(new MessageResponse("Mã xác nhận 8 chữ số đã được gửi tới email của bạn."));
    }

    @PostMapping("/api/auth/forgot-password/code")
    public ResponseEntity<MessageResponse> sendForgotPasswordCode(
            @Valid @RequestBody SignUpVerificationRequest request
    ) {
        String email = request.email().trim().toLowerCase();
        if (userRepository.existsByEmail(email)) {
            signUpVerificationService.sendCode(email);
        }
        return ResponseEntity.ok(new MessageResponse("Nếu email đã được đăng ký, mã xác nhận 8 chữ số đã được gửi tới hộp thư của bạn."));
    }

    @PostMapping("/api/auth/forgot-password/reset")
    @Transactional
    public ResponseEntity<MessageResponse> resetPassword(
            @Valid @RequestBody ForgotPasswordResetRequest request,
            HttpServletRequest httpRequest,
            HttpServletResponse httpResponse
    ) {
        String email = request.email().trim().toLowerCase();
        User user = userRepository.findByEmail(email).orElse(null);
        boolean verified = user != null
                && user.isEnabled()
                && user.isAccountNonLocked()
                && signUpVerificationService.verifyCode(email, request.verificationCode());

        if (!verified) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(new MessageResponse("Mã xác nhận không hợp lệ hoặc đã hết hạn."));
        }

        user.setPassword(passwordEncoder.encode(request.newPassword()));
        userRepository.save(user);
        authSessionService.authenticateAndSaveSession(email, request.newPassword(), httpRequest, httpResponse);
        return ResponseEntity.ok(new MessageResponse("Đặt lại mật khẩu thành công."));
    }

    @GetMapping({
            "/api/v1/auth/availability",
            "/api/auth/check-duplicate"
    })
    public ResponseEntity<AvailabilityResponse> checkAvailability(
            @RequestParam(required = false) String username,
            @RequestParam(required = false) String email
    ) {
        boolean usernameExists = username != null
                && !username.trim().isEmpty()
                && userRepository.existsByUsername(username.trim());
        boolean emailExists = email != null
                && !email.trim().isEmpty()
                && userRepository.existsByEmail(email.trim().toLowerCase());

        return ResponseEntity.ok(new AvailabilityResponse(usernameExists, emailExists));
    }

    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<MessageResponse> handleIllegalState(IllegalStateException ex) {
        HttpStatus status = ex.getMessage() != null && ex.getMessage().contains("wait")
                ? HttpStatus.TOO_MANY_REQUESTS
                : HttpStatus.INTERNAL_SERVER_ERROR;
        return ResponseEntity.status(status).body(new MessageResponse(ex.getMessage()));
    }
}
