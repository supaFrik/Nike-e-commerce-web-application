package vn.demo.nike.features.auth.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import vn.demo.nike.features.auth.request.SignupForm;
import vn.demo.nike.features.auth.service.AuthSessionService;
import vn.demo.nike.features.auth.service.SignUpVerificationService;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.enums.Role;
import vn.demo.nike.features.user.repository.UserRepository;

import java.text.Normalizer;
import java.util.Locale;

@Controller
@RequiredArgsConstructor
public class AuthPageController {

    public static final String LAST_LOGIN_EMAIL_ATTR = "LAST_LOGIN_EMAIL";

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final SignUpVerificationService signUpVerificationService;
    private final AuthSessionService authSessionService;

    @GetMapping({"/login", "/register"})
    public String loginPage(Authentication authentication, HttpServletRequest request, Model model) {
        if (authentication != null
                && authentication.isAuthenticated()
                && !(authentication instanceof AnonymousAuthenticationToken)) {
            return "redirect:/";
        }
        HttpSession session = request.getSession(false);
        if (session != null) {
            Object lastEmail = session.getAttribute(LAST_LOGIN_EMAIL_ATTR);
            if (lastEmail instanceof String email && !email.isBlank()) {
                model.addAttribute("lastLoginEmail", email);
                session.removeAttribute(LAST_LOGIN_EMAIL_ATTR);
            }
        }
        model.addAttribute("signupForm", new SignupForm());
        return "user/auth";
    }

    @PostMapping("/signup")
    public String signupPage(
            @Valid SignupForm signupForm,
            BindingResult bindingResult,
            HttpServletRequest request,
            HttpServletResponse response,
            Model model
    ) {
        if (bindingResult.hasErrors()) {
            model.addAttribute("signupError", "Vui lòng kiểm tra lại thông tin đăng ký.");
            return "user/auth";
        }

        String normalizedEmail = signupForm.getEmail().trim().toLowerCase();
        String firstName = signupForm.getFirstName().trim();
        String lastName = signupForm.getLastName().trim();
        signupForm.setEmail(normalizedEmail);
        signupForm.setFirstName(firstName);
        signupForm.setLastName(lastName);

        if (userRepository.existsByEmail(normalizedEmail)) {
            bindingResult.rejectValue("email", "email.exists", "Email này đã được đăng ký.");
            return "user/auth";
        }

        boolean verified = signUpVerificationService.verifyCode(normalizedEmail, signupForm.getVerificationCode());
        if (!verified) {
            bindingResult.rejectValue("verificationCode", "verificationCode.invalid", "Mã xác nhận không hợp lệ hoặc đã hết hạn.");
            return "user/auth";
        }

        User user = new User();
        user.setEmail(normalizedEmail);
        user.setFirstName(firstName);
        user.setLastName(lastName);
        user.setDateOfBirth(signupForm.getDateOfBirth());
        user.setUsername(generateUniqueUsername(firstName, lastName, normalizedEmail));
        user.setPassword(passwordEncoder.encode(signupForm.getPassword()));
        user.setRole(Role.USER);
        user.setLocked(false);
        user.setEnabled(true);

        userRepository.save(user);
        authSessionService.authenticateAndSaveSession(normalizedEmail, signupForm.getPassword(), request, response);

        return "redirect:" + authSessionService.resolvePostAuthRedirect(request, response);
    }

    private String generateUniqueUsername(String firstName, String lastName, String email) {
        String raw = Normalizer.normalize((firstName + " " + lastName).trim(), Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]", "");
        if (raw.length() < 3) {
            raw = email.substring(0, email.indexOf('@')).toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]", "");
        }
        if (raw.length() < 3) {
            raw = "member";
        }
        String base = raw.length() > 35 ? raw.substring(0, 35) : raw;
        String candidate = base;
        int suffix = 1;
        while (userRepository.existsByUsername(candidate)) {
            candidate = base + suffix++;
        }
        return candidate;
    }
}
