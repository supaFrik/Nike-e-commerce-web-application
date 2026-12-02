(() => {
  const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  const CODE_REGEX = /^\d{8}$/;
  const PASSWORD_REGEX = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)\S{8,72}$/;
  const RESEND_COOLDOWN_SECONDS = 30;

  const LEGAL_TEXTS = {
    privacy: {
      title: "Chính sách bảo mật Nike",
      body: "Thông tin tài khoản của bạn (email, họ tên, ngày sinh và lịch sử đơn hàng) được sử dụng để xác thực Thành viên Nike, xử lý đơn hàng, giao nhận và cung cấp ưu đãi sinh nhật dành riêng cho thành viên."
    },
    terms: {
      title: "Điều khoản sử dụng Nike",
      body: "Bằng việc tạo tài khoản hoặc đăng nhập, bạn cam kết cung cấp thông tin chính xác, bảo mật mã xác nhận 8 chữ số / mật khẩu cá nhân và tuân thủ các quy định mua hàng của cửa hàng."
    }
  };

  document.addEventListener("DOMContentLoaded", () => {
    const runtime = document.getElementById("appRuntime");
    const ctx = (window.APP_CTX ?? runtime?.dataset?.appCtx ?? "").replace(/\/$/, "");
    const csrfToken = runtime?.dataset?.csrfToken ?? "";
    const csrfHeader = runtime?.dataset?.csrfHeader ?? "";

    const alertBox = document.getElementById("authAlert");
    const alertText = document.getElementById("authAlertText");
    const stepNodes = Array.from(document.querySelectorAll("[data-auth-step]"));

    const lookupForm = document.getElementById("lookupForm");
    const lookupEmailInput = document.getElementById("lookupEmail");
    const lookupEmailError = document.getElementById("lookupEmailError");
    const lookupContinueBtn = document.getElementById("lookupContinueBtn");

    const signInForm = document.getElementById("signInForm");
    const signInEmailDisplay = document.getElementById("signInEmailDisplay");
    const signInEmailHidden = document.getElementById("signInEmailHidden");
    const signInPasswordInput = document.getElementById("signInPassword");
    const signInPasswordError = document.getElementById("signInPasswordError");
    const signInSubmitBtn = document.getElementById("signInSubmitBtn");

    const signUpForm = document.getElementById("signUpForm");
    const signUpEmailDisplay = document.getElementById("signUpEmailDisplay");
    const signUpEmailHidden = document.getElementById("signUpEmailHidden");
    const signUpCodeInput = document.getElementById("signUpVerificationCode");
    const signUpFirstNameInput = document.getElementById("signUpFirstName");
    const signUpLastNameInput = document.getElementById("signUpLastName");
    const signUpPasswordInput = document.getElementById("signUpPassword");
    const signUpDobInput = document.getElementById("signUpDob");
    const signUpTermsInput = document.getElementById("signUpTermsAccepted");
    const signUpSubmitBtn = document.getElementById("signUpSubmitBtn");

    const forgotForm = document.getElementById("forgotForm");
    const forgotEmailDisplay = document.getElementById("forgotEmailDisplay");
    const forgotCodeInput = document.getElementById("forgotVerificationCode");
    const forgotPasswordInput = document.getElementById("forgotNewPassword");
    const forgotSubmitBtn = document.getElementById("forgotSubmitBtn");

    const countrySelect = document.getElementById("countrySelect");
    const countryDisplayLabel = document.getElementById("countryDisplayLabel");
    const legalDialog = document.getElementById("legalDialog");

    let currentEmail = (lookupEmailInput?.value ?? "").trim().toLowerCase();

    if (signUpDobInput) {
      signUpDobInput.max = new Date().toISOString().split("T")[0];
    }

    /** @param {string} message */
    const showGlobalAlert = (message) => {
      if (!alertBox || !alertText) return;
      alertText.textContent = message ?? "";
      alertBox.classList.toggle("is-visible", Boolean(message));
    };

    /**
     * @param {HTMLElement|null} input
     * @param {HTMLElement|null} errorEl
     * @param {string} message
     */
    const setFieldError = (input, errorEl, message) => {
      if (input) input.classList.toggle("is-invalid", Boolean(message));
      if (errorEl) {
        errorEl.textContent = message ?? "";
        errorEl.classList.toggle("is-visible", Boolean(message));
      }
    };

    /** @param {HTMLButtonElement|null} button @param {boolean} loading */
    const setButtonLoading = (button, loading) => {
      if (!button) return;
      button.disabled = loading;
      button.classList.toggle("is-loading", loading);
    };

    /** @param {string} path @param {Record<string, unknown>} payload */
    const postJson = async (path, payload) => {
      const headers = {
        Accept: "application/json",
        "Content-Type": "application/json"
      };
      if (csrfToken && csrfHeader) {
        headers[csrfHeader] = csrfToken;
      }
      const response = await fetch(`${ctx}${path}`, {
        method: "POST",
        headers,
        body: JSON.stringify(payload)
      });
      const data = await response.json().catch(() => ({}));
      if (!response.ok) {
        throw new Error(data?.message || `HTTP ${response.status}`);
      }
      return data;
    };

    /** @param {string} stepName @param {{ preserveAlert?: boolean }} [options] */
    const goToStep = (stepName, options = {}) => {
      if (!options.preserveAlert) {
        showGlobalAlert("");
      }
      for (const node of stepNodes) {
        node.classList.toggle("is-active", node.dataset.authStep === stepName);
      }

      if (stepName === "lookup") {
        if (lookupEmailInput) {
          lookupEmailInput.value = currentEmail;
          lookupEmailInput.focus();
        }
      } else if (stepName === "signin") {
        if (signInEmailDisplay) signInEmailDisplay.textContent = currentEmail;
        if (signInEmailHidden) signInEmailHidden.value = currentEmail;
        signInPasswordInput?.focus();
      } else if (stepName === "signup") {
        if (signUpEmailDisplay) signUpEmailDisplay.textContent = currentEmail;
        if (signUpEmailHidden) signUpEmailHidden.value = currentEmail;
        signUpCodeInput?.focus();
      } else if (stepName === "forgot") {
        if (forgotEmailDisplay) forgotEmailDisplay.textContent = currentEmail;
        forgotCodeInput?.focus();
      }
    };

    /**
     * Manages verification code dispatch and 30s resend countdown for a step.
     */
    const createResendManager = ({ buttonId, countdownId, endpoint, onError }) => {
      const button = document.getElementById(buttonId);
      const countdownEl = document.getElementById(countdownId);
      let timerId = null;
      let remaining = 0;

      const render = () => {
        if (!button || !countdownEl) return;
        if (remaining <= 0) {
          window.clearInterval(timerId);
          timerId = null;
          button.disabled = false;
          button.textContent = "Gửi lại";
          countdownEl.textContent = "";
          return;
        }
        button.disabled = true;
        button.textContent = `Gửi lại (${remaining}s)`;
        countdownEl.textContent = `Bạn có thể yêu cầu gửi lại mã sau ${remaining} giây.`;
        remaining -= 1;
      };

      const startCooldown = () => {
        remaining = RESEND_COOLDOWN_SECONDS;
        render();
        window.clearInterval(timerId);
        timerId = window.setInterval(render, 1000);
      };

      const sendCode = async () => {
        if (!EMAIL_REGEX.test(currentEmail)) return false;
        showGlobalAlert("");
        if (button) button.disabled = true;
        try {
          await postJson(endpoint, { email: currentEmail });
          startCooldown();
          return true;
        } catch (error) {
          if (button) button.disabled = false;
          onError?.(error?.message || "Không thể gửi mã xác nhận. Vui lòng thử lại.");
          return false;
        }
      };

      button?.addEventListener("click", () => {
        void sendCode();
      });

      return { sendCode };
    };

    const signUpResend = createResendManager({
      buttonId: "signUpResendBtn",
      countdownId: "signUpCountdown",
      endpoint: "/api/auth/signup-verification-code",
      onError: (msg) => showGlobalAlert(msg)
    });

    const forgotResend = createResendManager({
      buttonId: "forgotResendBtn",
      countdownId: "forgotCountdown",
      endpoint: "/api/auth/forgot-password/code",
      onError: (msg) => showGlobalAlert(msg)
    });

    // Live password strength checklist binder
    for (const list of document.querySelectorAll("[data-password-rules-for]")) {
      const targetInput = document.getElementById(list.dataset.passwordRulesFor ?? "");
      if (!targetInput) continue;
      const syncRules = () => {
        const value = targetInput.value ?? "";
        const checks = {
          length: value.length >= 8 && !/\s/.test(value),
          mix: /[a-z]/.test(value) && /[A-Z]/.test(value) && /\d/.test(value)
        };
        for (const item of list.querySelectorAll("[data-rule]")) {
          item.classList.toggle("is-met", Boolean(checks[item.dataset.rule ?? ""]));
        }
      };
      targetInput.addEventListener("input", syncRules);
      syncRules();
    }

    // Numeric-only enforcement on 8-digit code inputs
    for (const input of [signUpCodeInput, forgotCodeInput]) {
      input?.addEventListener("input", () => {
        input.value = input.value.replace(/\D/g, "").slice(0, 8);
      });
    }

    // Password visibility toggles
    for (const btn of document.querySelectorAll("[data-toggle-password]")) {
      btn.addEventListener("click", () => {
        const input = document.getElementById(btn.dataset.togglePassword ?? "");
        if (!input) return;
        const show = input.type === "password";
        input.type = show ? "text" : "password";
        btn.setAttribute("aria-pressed", String(show));
      });
    }

    // Country selector label sync
    countrySelect?.addEventListener("change", () => {
      const selected = countrySelect.options[countrySelect.selectedIndex];
      if (countryDisplayLabel && selected) {
        countryDisplayLabel.textContent = selected.textContent;
      }
    });

    // Edit email -> Step 1
    for (const btn of document.querySelectorAll("[data-edit-email]")) {
      btn.addEventListener("click", () => goToStep("lookup"));
    }

    // Legal dialog triggers
    for (const trigger of document.querySelectorAll("[data-legal-doc]")) {
      trigger.addEventListener("click", () => {
        const doc = LEGAL_TEXTS[trigger.dataset.legalDoc ?? ""] ?? LEGAL_TEXTS.privacy;
        const titleNode = document.getElementById("legalDialogTitle");
        const bodyNode = document.getElementById("legalDialogBody");
        if (titleNode) titleNode.textContent = doc.title;
        if (bodyNode) bodyNode.textContent = doc.body;
        legalDialog?.showModal?.();
      });
    }
    document.getElementById("closeLegalDialogBtn")?.addEventListener("click", () => {
      legalDialog?.close?.();
    });

    // STEP 1: Lookup submit
    lookupForm?.addEventListener("submit", async (event) => {
      event.preventDefault();
      showGlobalAlert("");
      const email = (lookupEmailInput?.value ?? "").trim().toLowerCase();

      if (!email) {
        setFieldError(lookupEmailInput, lookupEmailError, "Vui lòng nhập email của bạn.");
        return;
      }
      if (!EMAIL_REGEX.test(email)) {
        setFieldError(lookupEmailInput, lookupEmailError, "Địa chỉ email không đúng định dạng.");
        return;
      }
      setFieldError(lookupEmailInput, lookupEmailError, "");
      currentEmail = email;

      setButtonLoading(lookupContinueBtn, true);
      try {
        const result = await postJson("/api/auth/lookup", { email });
        if (result?.exists) {
          goToStep("signin");
        } else {
          goToStep("signup");
          await signUpResend.sendCode();
        }
      } catch (error) {
        showGlobalAlert(error?.message || "Không thể kiểm tra tài khoản lúc này. Vui lòng thử lại.");
      } finally {
        setButtonLoading(lookupContinueBtn, false);
      }
    });

    lookupEmailInput?.addEventListener("input", () => {
      setFieldError(lookupEmailInput, lookupEmailError, "");
    });

    // STEP 2A: Password submit + Forgot Password transition
    signInForm?.addEventListener("submit", (event) => {
      showGlobalAlert("");
      if (signInEmailHidden) {
        signInEmailHidden.value = currentEmail;
      }
      const password = signInPasswordInput?.value ?? "";
      if (!password) {
        event.preventDefault();
        setFieldError(signInPasswordInput, signInPasswordError, "Vui lòng nhập mật khẩu.");
        return;
      }
      setFieldError(signInPasswordInput, signInPasswordError, "");
      setButtonLoading(signInSubmitBtn, true);
    });

    signInPasswordInput?.addEventListener("input", () => {
      setFieldError(signInPasswordInput, signInPasswordError, "");
    });

    document.getElementById("openForgotPasswordBtn")?.addEventListener("click", async () => {
      goToStep("forgot");
      await forgotResend.sendCode();
    });

    document.getElementById("backToSignInBtn")?.addEventListener("click", () => {
      goToStep("signin");
    });

    // STEP 2B: Create Account submit
    signUpForm?.addEventListener("submit", (event) => {
      showGlobalAlert("");
      let valid = true;

      const code = (signUpCodeInput?.value ?? "").trim();
      const firstName = (signUpFirstNameInput?.value ?? "").trim();
      const lastName = (signUpLastNameInput?.value ?? "").trim();
      const password = signUpPasswordInput?.value ?? "";
      const dob = (signUpDobInput?.value ?? "").trim();
      const termsAccepted = Boolean(signUpTermsInput?.checked);

      const codeErrorEl = document.getElementById("signUpCodeError");
      const firstErrorEl = document.getElementById("signUpFirstNameError");
      const lastErrorEl = document.getElementById("signUpLastNameError");
      const passErrorEl = document.getElementById("signUpPasswordError");
      const dobErrorEl = document.getElementById("signUpDobError");
      const termsErrorEl = document.getElementById("signUpTermsError");

      if (!CODE_REGEX.test(code)) {
        setFieldError(signUpCodeInput, codeErrorEl, "Vui lòng nhập đủ 8 chữ số xác nhận.");
        valid = false;
      } else {
        setFieldError(signUpCodeInput, codeErrorEl, "");
      }

      if (!firstName) {
        setFieldError(signUpFirstNameInput, firstErrorEl, "Vui lòng nhập tên.");
        valid = false;
      } else {
        setFieldError(signUpFirstNameInput, firstErrorEl, "");
      }

      if (!lastName) {
        setFieldError(signUpLastNameInput, lastErrorEl, "Vui lòng nhập họ.");
        valid = false;
      } else {
        setFieldError(signUpLastNameInput, lastErrorEl, "");
      }

      if (!PASSWORD_REGEX.test(password)) {
        setFieldError(signUpPasswordInput, passErrorEl, "Mật khẩu phải từ 8 ký tự, gồm chữ hoa, chữ thường và số.");
        valid = false;
      } else {
        setFieldError(signUpPasswordInput, passErrorEl, "");
      }

      if (!dob) {
        setFieldError(signUpDobInput, dobErrorEl, "Vui lòng chọn ngày sinh.");
        valid = false;
      } else {
        setFieldError(signUpDobInput, dobErrorEl, "");
      }

      if (!termsAccepted) {
        setFieldError(null, termsErrorEl, "Bạn cần đồng ý với Chính sách bảo mật và Điều khoản sử dụng.");
        valid = false;
      } else {
        setFieldError(null, termsErrorEl, "");
      }

      if (!valid) {
        event.preventDefault();
        return;
      }
      if (signUpEmailHidden) {
        signUpEmailHidden.value = currentEmail;
      }
      setButtonLoading(signUpSubmitBtn, true);
    });

    // STEP 2C: Forgot Password reset submit
    forgotForm?.addEventListener("submit", async (event) => {
      event.preventDefault();
      showGlobalAlert("");
      const code = (forgotCodeInput?.value ?? "").trim();
      const newPassword = forgotPasswordInput?.value ?? "";
      const codeErrorEl = document.getElementById("forgotCodeError");
      const passErrorEl = document.getElementById("forgotPasswordError");
      let valid = true;

      if (!CODE_REGEX.test(code)) {
        setFieldError(forgotCodeInput, codeErrorEl, "Vui lòng nhập đủ 8 chữ số xác nhận.");
        valid = false;
      } else {
        setFieldError(forgotCodeInput, codeErrorEl, "");
      }

      if (!PASSWORD_REGEX.test(newPassword)) {
        setFieldError(forgotPasswordInput, passErrorEl, "Mật khẩu phải từ 8 ký tự, gồm chữ hoa, chữ thường và số.");
        valid = false;
      } else {
        setFieldError(forgotPasswordInput, passErrorEl, "");
      }

      if (!valid) return;

      setButtonLoading(forgotSubmitBtn, true);
      try {
        await postJson("/api/auth/forgot-password/reset", {
          email: currentEmail,
          verificationCode: code,
          newPassword
        });
        window.location.href = `${ctx}/`;
      } catch (error) {
        showGlobalAlert(error?.message || "Không thể đặt lại mật khẩu. Vui lòng kiểm tra mã xác nhận.");
      } finally {
        setButtonLoading(forgotSubmitBtn, false);
      }
    });

    // Restore server-driven state (signup validation error OR wrong password redirect)
    const init = document.getElementById("authInit")?.dataset ?? {};
    if (init.openSignUp === "true") {
      currentEmail = (init.signupEmail ?? currentEmail).trim().toLowerCase();
      goToStep("signup", { preserveAlert: true });
    } else if (init.lastLoginEmail) {
      currentEmail = init.lastLoginEmail.trim().toLowerCase();
      goToStep("signin", { preserveAlert: true });
    } else {
      goToStep("lookup", { preserveAlert: Boolean(init.loginError) });
    }
  });
})();
