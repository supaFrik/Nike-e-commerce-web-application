<%@ include file="/WEB-INF/views/common/variables.jsp" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chào mừng đến với Nike — Đăng nhập</title>
    <jsp:include page="/WEB-INF/views/user/layout/css.jsp" />
    <link rel="stylesheet" href="${env}/css/customer/auth/auth.css?v=nike20261202c">
</head>
<body class="auth-page">
    <c:set var="emailHasError" value="${not empty org.springframework.validation.BindingResult.signupForm.fieldErrors['email']}" />
    <c:set var="firstNameHasError" value="${not empty org.springframework.validation.BindingResult.signupForm.fieldErrors['firstName']}" />
    <c:set var="lastNameHasError" value="${not empty org.springframework.validation.BindingResult.signupForm.fieldErrors['lastName']}" />
    <c:set var="passwordHasError" value="${not empty org.springframework.validation.BindingResult.signupForm.fieldErrors['password']}" />
    <c:set var="dobHasError" value="${not empty org.springframework.validation.BindingResult.signupForm.fieldErrors['dateOfBirth']}" />
    <c:set var="codeHasError" value="${not empty org.springframework.validation.BindingResult.signupForm.fieldErrors['verificationCode']}" />
    <c:set var="termsHasError" value="${not empty org.springframework.validation.BindingResult.signupForm.fieldErrors['termsAccepted']}" />
    <c:set var="hasSignUpErrors" value="${emailHasError or firstNameHasError or lastNameHasError or passwordHasError or dobHasError or codeHasError or termsHasError or not empty signupError}" />

    <c:set var="loginBadgeMessage" value="" />
    <c:choose>
        <c:when test="${not empty loginError}">
            <c:set var="loginBadgeMessage" value="${loginError}" />
        </c:when>
        <c:when test="${param.error != null}">
            <c:set var="loginBadgeMessage" value="Email hoặc mật khẩu không chính xác." />
        </c:when>
        <c:when test="${param.oauthError != null}">
            <c:set var="loginBadgeMessage" value="Đăng nhập Google không thành công. Vui lòng thử lại." />
        </c:when>
        <c:when test="${param.expired != null}">
            <c:set var="loginBadgeMessage" value="Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại." />
        </c:when>
    </c:choose>

    <div id="appRuntime" hidden data-app-ctx="${env}" data-csrf-token="${_csrf.token}" data-csrf-header="${_csrf.headerName}"></div>
    <div
        id="authInit"
        hidden
        data-last-login-email="${fn:escapeXml(lastLoginEmail)}"
        data-login-error="${fn:escapeXml(loginBadgeMessage)}"
        data-open-sign-up="${hasSignUpErrors}"
        data-signup-email="${fn:escapeXml(signupForm.email)}"
        data-signup-error="${fn:escapeXml(signupError)}">
    </div>

    <main class="nike-auth-shell" aria-label="Xác thực tài khoản Nike">
        <div class="nike-auth-card">
            <a href="${env}/" class="nike-auth-logos" aria-label="Về trang chủ Nike">
                <img src="${env}/images/e0891c394d4f7b7c09e783e29df07505.png" alt="Nike" class="nike-auth-swoosh">
                <img src="${env}/images/air-jordan-logo.png" alt="Jordan" class="nike-auth-jordan">
            </a>

            <div class="nike-auth-alert${not empty loginBadgeMessage or not empty signupError ? ' is-visible' : ''}" id="authAlert" role="alert" aria-live="assertive">
                <span class="nike-auth-alert-icon" aria-hidden="true">!</span>
                <span id="authAlertText">${fn:escapeXml(not empty signupError ? signupError : loginBadgeMessage)}</span>
            </div>

            <!-- STEP 1: Email-First Lookup -->
            <section class="nike-auth-step is-active" id="stepLookup" data-auth-step="lookup">
                <h1 class="nike-auth-title">Nhập email của bạn để tham gia hoặc đăng nhập.</h1>

                <div class="nike-country-bar">
                    <span id="countryDisplayLabel">Việt Nam</span>
                    <div class="nike-country-select-wrap">
                        <span class="nike-country-change-label">Thay đổi</span>
                        <select id="countrySelect" class="nike-country-select" aria-label="Thay đổi quốc gia">
                            <option value="VN" selected>Việt Nam</option>
                            <option value="US">United States</option>
                            <option value="GB">United Kingdom</option>
                            <option value="JP">Nhật Bản (Japan)</option>
                            <option value="KR">Hàn Quốc (South Korea)</option>
                            <option value="SG">Singapore</option>
                        </select>
                    </div>
                </div>

                <form id="lookupForm" novalidate>
                    <div class="nike-field-group">
                        <label class="nike-field-label" for="lookupEmail">Email*</label>
                        <input
                            type="email"
                            id="lookupEmail"
                            class="nike-input"
                            placeholder="Nhập địa chỉ email"
                            autocomplete="email"
                            value="${fn:escapeXml(not empty lastLoginEmail ? lastLoginEmail : signupForm.email)}"
                            required>
                        <div class="nike-field-error" id="lookupEmailError"></div>
                    </div>

                    <p class="nike-legal-copy">
                        Bằng việc tiếp tục, tôi đồng ý với
                        <button type="button" data-legal-doc="privacy">Chính sách bảo mật</button>
                        và
                        <button type="button" data-legal-doc="terms">Điều khoản sử dụng</button>
                        của Nike.
                    </p>

                    <div class="nike-actions-row">
                        <button type="submit" class="nike-pill-btn" id="lookupContinueBtn">
                            <span class="nike-spinner" aria-hidden="true"></span>
                            <span>Tiếp tục</span>
                        </button>
                    </div>
                </form>

                <div class="nike-sso-section">
                    <a href="${pageContext.request.contextPath}/oauth2/authorization/google" class="nike-google-btn" aria-label="Tiếp tục với Google">
                        <svg width="20" height="20" viewBox="0 0 24 24" aria-hidden="true">
                            <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z"/>
                            <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z"/>
                            <path fill="#FBBC05" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z"/>
                            <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z"/>
                        </svg>
                        <span>Tiếp tục với Google</span>
                    </a>
                </div>
            </section>

            <!-- STEP 2A: Returning Member Password -->
            <section class="nike-auth-step" id="stepSignIn" data-auth-step="signin">
                <h1 class="nike-auth-title">Nhập mật khẩu của bạn.</h1>
                <div class="nike-email-edit-row">
                    <span id="signInEmailDisplay"></span>
                    <button type="button" class="nike-text-link" data-edit-email>Chỉnh sửa</button>
                </div>

                <form id="signInForm" method="post" action="${pageContext.request.contextPath}/login" novalidate>
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                    <input type="hidden" name="email" id="signInEmailHidden" value="${fn:escapeXml(lastLoginEmail)}" />

                    <div class="nike-field-group">
                        <label class="nike-field-label" for="signInPassword">Mật khẩu*</label>
                        <div class="nike-input-box">
                            <input
                                type="password"
                                name="password"
                                id="signInPassword"
                                class="nike-input nike-input--with-action"
                                placeholder="Nhập mật khẩu"
                                autocomplete="current-password"
                                required>
                            <button type="button" class="nike-input-action-btn" data-toggle-password="signInPassword" aria-label="Hiển thị mật khẩu" aria-pressed="false">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                    <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                    <circle cx="12" cy="12" r="3"></circle>
                                </svg>
                            </button>
                        </div>
                        <div class="nike-field-error" id="signInPasswordError"></div>
                    </div>

                    <div class="nike-actions-row nike-actions-row--split">
                        <button type="button" class="nike-text-link" id="openForgotPasswordBtn">Quên mật khẩu?</button>
                        <button type="submit" class="nike-pill-btn" id="signInSubmitBtn">
                            <span class="nike-spinner" aria-hidden="true"></span>
                            <span>Đăng nhập</span>
                        </button>
                    </div>
                </form>
            </section>

            <!-- STEP 2B: New Nike Member Join Us -->
            <section class="nike-auth-step" id="stepSignUp" data-auth-step="signup">
                <h1 class="nike-auth-title">Bây giờ hãy trở thành Thành viên Nike.</h1>
                <div class="nike-email-edit-row">
                    <span>Chúng tôi đã gửi mã đến <strong id="signUpEmailDisplay"></strong></span>
                    <button type="button" class="nike-text-link" data-edit-email>Chỉnh sửa</button>
                </div>

                <form id="signUpForm" method="post" action="${env}/signup" novalidate>
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                    <input type="hidden" name="email" id="signUpEmailHidden" value="${fn:escapeXml(signupForm.email)}" />

                    <div class="nike-field-group">
                        <label class="nike-field-label" for="signUpVerificationCode">Mã xác nhận*</label>
                        <div class="nike-input-box">
                            <input
                                type="text"
                                name="verificationCode"
                                id="signUpVerificationCode"
                                class="nike-input nike-input--with-resend${codeHasError ? ' is-invalid' : ''}"
                                placeholder="Nhập mã 8 chữ số"
                                inputmode="numeric"
                                maxlength="8"
                                autocomplete="one-time-code"
                                value="${fn:escapeXml(signupForm.verificationCode)}"
                                required>
                            <button type="button" class="nike-resend-btn" id="signUpResendBtn">Gửi lại</button>
                        </div>
                        <div class="nike-field-error${codeHasError ? ' is-visible' : ''}" id="signUpCodeError">
                            <c:if test="${codeHasError}">${fn:escapeXml(org.springframework.validation.BindingResult.signupForm.fieldErrors['verificationCode'][0].defaultMessage)}</c:if>
                        </div>
                        <div class="nike-field-hint" id="signUpCountdown"></div>
                    </div>

                    <div class="nike-name-grid">
                        <div class="nike-field-group">
                            <label class="nike-field-label" for="signUpFirstName">Tên*</label>
                            <input
                                type="text"
                                name="firstName"
                                id="signUpFirstName"
                                class="nike-input${firstNameHasError ? ' is-invalid' : ''}"
                                placeholder="Tên"
                                autocomplete="given-name"
                                value="${fn:escapeXml(signupForm.firstName)}"
                                required>
                            <div class="nike-field-error${firstNameHasError ? ' is-visible' : ''}" id="signUpFirstNameError">
                                <c:if test="${firstNameHasError}">${fn:escapeXml(org.springframework.validation.BindingResult.signupForm.fieldErrors['firstName'][0].defaultMessage)}</c:if>
                            </div>
                        </div>

                        <div class="nike-field-group">
                            <label class="nike-field-label" for="signUpLastName">Họ*</label>
                            <input
                                type="text"
                                name="lastName"
                                id="signUpLastName"
                                class="nike-input${lastNameHasError ? ' is-invalid' : ''}"
                                placeholder="Họ"
                                autocomplete="family-name"
                                value="${fn:escapeXml(signupForm.lastName)}"
                                required>
                            <div class="nike-field-error${lastNameHasError ? ' is-visible' : ''}" id="signUpLastNameError">
                                <c:if test="${lastNameHasError}">${fn:escapeXml(org.springframework.validation.BindingResult.signupForm.fieldErrors['lastName'][0].defaultMessage)}</c:if>
                            </div>
                        </div>
                    </div>

                    <div class="nike-field-group">
                        <label class="nike-field-label" for="signUpPassword">Mật khẩu*</label>
                        <div class="nike-input-box">
                            <input
                                type="password"
                                name="password"
                                id="signUpPassword"
                                class="nike-input nike-input--with-action${passwordHasError ? ' is-invalid' : ''}"
                                placeholder="Tạo mật khẩu"
                                autocomplete="new-password"
                                required>
                            <button type="button" class="nike-input-action-btn" data-toggle-password="signUpPassword" aria-label="Hiển thị mật khẩu" aria-pressed="false">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                    <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                    <circle cx="12" cy="12" r="3"></circle>
                                </svg>
                            </button>
                        </div>
                        <div class="nike-field-error${passwordHasError ? ' is-visible' : ''}" id="signUpPasswordError">
                            <c:if test="${passwordHasError}">${fn:escapeXml(org.springframework.validation.BindingResult.signupForm.fieldErrors['password'][0].defaultMessage)}</c:if>
                        </div>
                        <ul class="nike-password-rules" data-password-rules-for="signUpPassword">
                            <li data-rule="length">Tối thiểu 8 ký tự</li>
                            <li data-rule="mix">Gồm chữ hoa, chữ thường và ít nhất 1 chữ số</li>
                        </ul>
                    </div>

                    <div class="nike-field-group">
                        <label class="nike-field-label" for="signUpDob">Ngày sinh*</label>
                        <input
                            type="date"
                            name="dateOfBirth"
                            id="signUpDob"
                            class="nike-input${dobHasError ? ' is-invalid' : ''}"
                            value="${fn:escapeXml(signupForm.dateOfBirth)}"
                            required>
                        <div class="nike-field-error${dobHasError ? ' is-visible' : ''}" id="signUpDobError">
                            <c:if test="${dobHasError}">${fn:escapeXml(org.springframework.validation.BindingResult.signupForm.fieldErrors['dateOfBirth'][0].defaultMessage)}</c:if>
                        </div>
                        <div class="nike-field-hint">Nhận Ưu đãi Thành viên Nike vào ngày sinh nhật của bạn.</div>
                    </div>

                    <label class="nike-checkbox-row" for="signUpTermsAccepted">
                        <input type="checkbox" name="termsAccepted" id="signUpTermsAccepted" value="true" <c:if test="${signupForm.termsAccepted}">checked</c:if>>
                        <span>
                            Tôi đồng ý với
                            <button type="button" class="nike-text-link" style="min-height:auto;display:inline;" data-legal-doc="privacy">Chính sách bảo mật</button>
                            và
                            <button type="button" class="nike-text-link" style="min-height:auto;display:inline;" data-legal-doc="terms">Điều khoản sử dụng</button>
                            của Nike.
                        </span>
                    </label>
                    <div class="nike-field-error${termsHasError ? ' is-visible' : ''}" id="signUpTermsError" style="margin-top:-16px;margin-bottom:16px;">
                        <c:if test="${termsHasError}">${fn:escapeXml(org.springframework.validation.BindingResult.signupForm.fieldErrors['termsAccepted'][0].defaultMessage)}</c:if>
                    </div>

                    <div class="nike-actions-row">
                        <button type="submit" class="nike-pill-btn" id="signUpSubmitBtn">
                            <span class="nike-spinner" aria-hidden="true"></span>
                            <span>Tạo tài khoản</span>
                        </button>
                    </div>
                </form>
            </section>

            <!-- STEP 2C: Forgot Password Reset -->
            <section class="nike-auth-step" id="stepForgot" data-auth-step="forgot">
                <h1 class="nike-auth-title">Đặt lại mật khẩu của bạn.</h1>
                <div class="nike-email-edit-row">
                    <span>Chúng tôi đã gửi mã đến <strong id="forgotEmailDisplay"></strong></span>
                    <button type="button" class="nike-text-link" data-edit-email>Chỉnh sửa</button>
                </div>

                <form id="forgotForm" novalidate>
                    <div class="nike-field-group">
                        <label class="nike-field-label" for="forgotVerificationCode">Mã xác nhận*</label>
                        <div class="nike-input-box">
                            <input
                                type="text"
                                id="forgotVerificationCode"
                                class="nike-input nike-input--with-resend"
                                placeholder="Nhập mã 8 chữ số"
                                inputmode="numeric"
                                maxlength="8"
                                autocomplete="one-time-code"
                                required>
                            <button type="button" class="nike-resend-btn" id="forgotResendBtn">Gửi lại</button>
                        </div>
                        <div class="nike-field-error" id="forgotCodeError"></div>
                        <div class="nike-field-hint" id="forgotCountdown"></div>
                    </div>

                    <div class="nike-field-group">
                        <label class="nike-field-label" for="forgotNewPassword">Mật khẩu mới*</label>
                        <div class="nike-input-box">
                            <input
                                type="password"
                                id="forgotNewPassword"
                                class="nike-input nike-input--with-action"
                                placeholder="Nhập mật khẩu mới"
                                autocomplete="new-password"
                                required>
                            <button type="button" class="nike-input-action-btn" data-toggle-password="forgotNewPassword" aria-label="Hiển thị mật khẩu mới" aria-pressed="false">
                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                                    <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                                    <circle cx="12" cy="12" r="3"></circle>
                                </svg>
                            </button>
                        </div>
                        <div class="nike-field-error" id="forgotPasswordError"></div>
                        <ul class="nike-password-rules" data-password-rules-for="forgotNewPassword">
                            <li data-rule="length">Tối thiểu 8 ký tự</li>
                            <li data-rule="mix">Gồm chữ hoa, chữ thường và ít nhất 1 chữ số</li>
                        </ul>
                    </div>

                    <div class="nike-actions-row nike-actions-row--split">
                        <button type="button" class="nike-text-link" id="backToSignInBtn">Quay lại đăng nhập</button>
                        <button type="submit" class="nike-pill-btn" id="forgotSubmitBtn">
                            <span class="nike-spinner" aria-hidden="true"></span>
                            <span>Lưu mật khẩu</span>
                        </button>
                    </div>
                </form>
            </section>
        </div>
    </main>

    <dialog id="legalDialog" class="nike-legal-dialog" aria-labelledby="legalDialogTitle">
        <h2 id="legalDialogTitle">Điều khoản &amp; Bảo mật Nike</h2>
        <p id="legalDialogBody"></p>
        <div class="nike-actions-row">
            <button type="button" class="nike-pill-btn" id="closeLegalDialogBtn">Đóng</button>
        </div>
    </dialog>

    <script src="${env}/js/common/runtime.js"></script>
    <script src="${env}/js/common/waiting-overlay.js"></script>
    <script src="${env}/js/customer/pages/auth.js?v=nike20261202c"></script>
</body>
</html>
