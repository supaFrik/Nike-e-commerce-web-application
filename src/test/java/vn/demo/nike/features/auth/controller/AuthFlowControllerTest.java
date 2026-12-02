package vn.demo.nike.features.auth.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.ui.ConcurrentModel;
import org.springframework.validation.BeanPropertyBindingResult;
import org.springframework.validation.BindingResult;
import vn.demo.nike.features.auth.dto.EmailLookupResponse;
import vn.demo.nike.features.auth.dto.MessageResponse;
import vn.demo.nike.features.auth.request.ForgotPasswordResetRequest;
import vn.demo.nike.features.auth.request.SignUpVerificationRequest;
import vn.demo.nike.features.auth.request.SignupForm;
import vn.demo.nike.features.auth.service.AuthSessionService;
import vn.demo.nike.features.auth.service.SignUpVerificationService;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.UserRepository;

import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class AuthFlowControllerTest {

    @Mock private UserRepository userRepository;
    @Mock private SignUpVerificationService signUpVerificationService;
    @Mock private PasswordEncoder passwordEncoder;
    @Mock private AuthSessionService authSessionService;
    @Mock private HttpServletRequest request;
    @Mock private HttpServletResponse response;

    @InjectMocks private AuthApiController authApiController;
    @InjectMocks private AuthPageController authPageController;

    @Test
    void lookupEmail_normalizesCaseAndReturnsExists() {
        when(userRepository.existsByEmail("member@nike.test")).thenReturn(true);

        ResponseEntity<EmailLookupResponse> res = authApiController.lookupEmail(
                new SignUpVerificationRequest("  Member@Nike.Test ")
        );

        assertEquals(HttpStatus.OK, res.getStatusCode());
        assertNotNull(res.getBody());
        assertTrue(res.getBody().exists());
    }

    @Test
    void forgotPasswordCode_onlySendsWhenUserExists() {
        when(userRepository.existsByEmail("missing@nike.test")).thenReturn(false);

        ResponseEntity<MessageResponse> res = authApiController.sendForgotPasswordCode(
                new SignUpVerificationRequest("missing@nike.test")
        );

        assertEquals(HttpStatus.OK, res.getStatusCode());
        verify(signUpVerificationService, never()).sendCode(anyString());
    }

    @Test
    void resetPassword_whenCodeValid_updatesPasswordAndAuthenticatesSession() {
        User user = new User();
        user.setEmail("member@nike.test");
        user.setEnabled(true);
        user.setLocked(false);

        when(userRepository.findByEmail("member@nike.test")).thenReturn(Optional.of(user));
        when(signUpVerificationService.verifyCode("member@nike.test", "12345678")).thenReturn(true);
        when(passwordEncoder.encode("NewPass123")).thenReturn("ENCODED");

        ResponseEntity<MessageResponse> res = authApiController.resetPassword(
                new ForgotPasswordResetRequest("member@nike.test", "12345678", "NewPass123"),
                request,
                response
        );

        assertEquals(HttpStatus.OK, res.getStatusCode());
        assertEquals("ENCODED", user.getPassword());
        verify(userRepository).save(user);
        verify(authSessionService).authenticateAndSaveSession("member@nike.test", "NewPass123", request, response);
    }

    @Test
    void resetPassword_whenCodeInvalid_returnsBadRequestAndDoesNotSave() {
        User user = new User();
        user.setEmail("member@nike.test");
        user.setEnabled(true);
        user.setLocked(false);

        when(userRepository.findByEmail("member@nike.test")).thenReturn(Optional.of(user));
        when(signUpVerificationService.verifyCode("member@nike.test", "00000000")).thenReturn(false);

        ResponseEntity<MessageResponse> res = authApiController.resetPassword(
                new ForgotPasswordResetRequest("member@nike.test", "00000000", "NewPass123"),
                request,
                response
        );

        assertEquals(HttpStatus.BAD_REQUEST, res.getStatusCode());
        verify(userRepository, never()).save(any());
        verify(authSessionService, never()).authenticateAndSaveSession(any(), any(), any(), any());
    }

    @Test
    void signupPage_whenValid_savesProfileFieldsAndAutoLogsIn() {
        SignupForm form = new SignupForm(
                "Minh",
                "Nguyễn",
                " NewUser@Nike.Test ",
                "NikePass123",
                LocalDate.of(1999, 5, 15),
                "87654321",
                true
        );
        BindingResult bindingResult = new BeanPropertyBindingResult(form, "signupForm");

        when(userRepository.existsByEmail("newuser@nike.test")).thenReturn(false);
        when(signUpVerificationService.verifyCode("newuser@nike.test", "87654321")).thenReturn(true);
        when(userRepository.existsByUsername("minhnguyen")).thenReturn(false);
        when(passwordEncoder.encode("NikePass123")).thenReturn("HASHED");
        when(authSessionService.resolvePostAuthRedirect(request, response)).thenReturn("/");

        String view = authPageController.signupPage(form, bindingResult, request, response, new ConcurrentModel());

        assertEquals("redirect:/", view);
        ArgumentCaptor<User> captor = ArgumentCaptor.forClass(User.class);
        verify(userRepository).save(captor.capture());
        assertEquals("Minh", captor.getValue().getFirstName());
        assertEquals("Nguyễn", captor.getValue().getLastName());
        assertEquals(LocalDate.of(1999, 5, 15), captor.getValue().getDateOfBirth());
        assertEquals("minhnguyen", captor.getValue().getUsername());
        verify(authSessionService).authenticateAndSaveSession("newuser@nike.test", "NikePass123", request, response);
    }
}
