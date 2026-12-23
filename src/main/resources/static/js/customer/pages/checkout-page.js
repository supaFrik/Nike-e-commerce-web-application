(function () {
  const ctx = (window.checkoutPageConfig?.env ?? window.APP_CTX ?? "").replace(/\/$/, "");
  const shippingRadios = document.querySelectorAll('input[name="shippingMethod"]');
  const paymentRadios = document.querySelectorAll('input[name="pay-method"]');
  const fulfillmentTabs = document.querySelectorAll("[data-fulfillment-tab]");
  const pickupStoreInfo = document.getElementById("pickupStoreInfo");

  const subtotalValue = parseFloat(document.getElementById("subtotalValue")?.value || "0") || 0;
  const discountValue = parseFloat(document.getElementById("discountValue")?.value || "0") || 0;
  const shippingCostDisplay = document.getElementById("shippingCostDisplay");
  const totalDisplay = document.getElementById("totalDisplay");

  const orderSummary = document.getElementById("orderSummary");
  const mobileSummaryToggle = document.getElementById("mobileSummaryToggle");
  const mobileSummaryTotal = document.getElementById("mobileSummaryTotal");

  const primarySubmit = document.getElementById("primary-submit");
  const terms = document.getElementById("terms");

  const savedAddressCard = document.getElementById("savedAddressCard");
  const toggleAddressFormBtn = document.getElementById("toggleAddressFormBtn");
  const closeAddressDrawerBtn = document.querySelector("[data-close-address-drawer]");
  const addressInputContainer = document.getElementById("addressInputContainer");
  const addressOptions = document.querySelectorAll("[data-address-option]");
  const addressSelect = document.getElementById("addressId");

  const recipientNameInput = document.getElementById("recipientName");
  const phoneInput = document.getElementById("phone");
  const line1Input = document.getElementById("line1");
  const line2Input = document.getElementById("line2");
  const cityInput = document.getElementById("city");
  const provinceInput = document.getElementById("province");
  const postalCodeInput = document.getElementById("postalCode");
  const countryInput = document.getElementById("country");
  const noteInput = document.getElementById("note");
  const errorBox = document.getElementById("checkoutError");

  const cardFields = document.getElementById("card-fields");
  const vnpayFields = document.getElementById("vnpay-fields");
  const sepayAccordionCard = document.getElementById("sepayAccordionCard");
  const sepayQrSkeleton = document.getElementById("sepayQrSkeleton");
  const sepayQrNeedInfo = document.getElementById("sepayQrNeedInfo");
  const sepayNeedInfoText = document.getElementById("sepayNeedInfoText");
  const sepayRetryQrBtn = document.getElementById("sepayRetryQrBtn");
  const sepayQrPanel = document.getElementById("sepay-qr-panel");
  const sepayQrImage = document.getElementById("sepayQrImage");
  const sepayBankCode = document.getElementById("sepayBankCode");
  const sepayAccountNumber = document.getElementById("sepayAccountNumber");
  const sepayAmount = document.getElementById("sepayAmount");
  const sepayAmountRaw = document.getElementById("sepayAmountRaw");
  const sepayPaymentCode = document.getElementById("sepayPaymentCode");
  const sepayPollStatus = document.getElementById("sepayPollStatus");
  const sepayOrderLink = document.getElementById("sepayOrderLink");
  const sepayDemoConfirmBtn = document.getElementById("sepayDemoConfirmBtn");
  const cardBrands = document.getElementById("card-brands");
  const bankCodeInput = document.getElementById("bank-code");
  const paymentLanguageInput = document.getElementById("payment-language");

  let sepayPollTimer = null;
  let currentSepayOrderId = null;
  let sepayPreparing = false;
  const resumeOrderId = window.checkoutPageConfig?.resumeOrderId || null;
  const resumePaymentMethod = (window.checkoutPageConfig?.resumePaymentMethod || "").toLowerCase();

  const csrfToken = document.querySelector('meta[name="_csrf"]')?.content;
  const csrfHeader = document.querySelector('meta[name="_csrf_header"]')?.content;

  const addressInputs = [
    recipientNameInput,
    phoneInput,
    line1Input,
    line2Input,
    cityInput,
    provinceInput,
    postalCodeInput,
    countryInput
  ];

  function fmtAmt(value) {
    const n = Math.round(Number(value) || 0);
    return n.toLocaleString("en-US") + "₫";
  }

  function currentShippingRadio() {
    return document.querySelector('input[name="shippingMethod"]:checked');
  }

  function currentPaymentMethod() {
    return document.querySelector('input[name="pay-method"]:checked')?.value || "cod";
  }

  function syncFulfillmentTabState(mode) {
    if (!fulfillmentTabs.length) {
      return;
    }
    const isPickup = mode === "pickup";
    fulfillmentTabs.forEach((tab) => {
      const active = tab.dataset.fulfillmentTab === (isPickup ? "pickup" : "delivery");
      tab.classList.toggle("active", active);
      tab.setAttribute("aria-pressed", active ? "true" : "false");
    });
    if (pickupStoreInfo) {
      pickupStoreInfo.classList.toggle("hidden", !isPickup);
    }
  }

  function updateShippingSummary() {
    const selected = currentShippingRadio();
    const rawCost = parseFloat(selected?.dataset.cost || "0") || 0;
    const shippingCost = (selected?.value === "STANDARD" && subtotalValue >= 1500000) ? 0 : rawCost;
    const total = subtotalValue + shippingCost - discountValue;

    document.querySelectorAll(".delivery-option").forEach((option) => option.classList.remove("selected"));
    selected?.closest(".delivery-option")?.classList.add("selected");

    if (selected) {
      syncFulfillmentTabState(selected.value === "PICKUP" ? "pickup" : "delivery");
    }

    if (shippingCostDisplay) {
      shippingCostDisplay.textContent = shippingCost === 0 ? "Miễn phí" : fmtAmt(shippingCost);
    }
    if (totalDisplay) {
      totalDisplay.textContent = fmtAmt(total);
    }
    if (mobileSummaryTotal) {
      mobileSummaryTotal.textContent = fmtAmt(total);
    }

    if (currentPaymentMethod() === "sepay" && currentSepayOrderId && selected?.value) {
      refreshSepayOrderShipping(currentSepayOrderId, selected.value);
    }
  }

  function renderSelectedAddressSummary() {
    const summary = document.getElementById("selectedAddressSummary");
    if (!summary) {
      return;
    }

    const parts = [
      line1Input?.value?.trim(),
      line2Input?.value?.trim(),
      cityInput?.value?.trim(),
      provinceInput?.value?.trim(),
      postalCodeInput?.value?.trim(),
      countryInput?.value?.trim()
    ].filter(Boolean);

    const recipientText = recipientNameInput?.value?.trim() || "Địa chỉ giao hàng";
    const addressLineText = parts.join(", ") || "Thông tin sẽ được lấy từ form bạn đang nhập.";
    const phoneText = phoneInput?.value?.trim() || "";

    const strongEl = document.createElement("strong");
    strongEl.textContent = recipientText;

    const addrPara = document.createElement("p");
    addrPara.textContent = addressLineText;

    const phonePara = document.createElement("p");
    phonePara.textContent = phoneText;

    summary.replaceChildren(strongEl, addrPara, phonePara);
  }

  function applyDatasetToAddressInputs(dataset) {
    if (!dataset) {
      return;
    }
    if (recipientNameInput) recipientNameInput.value = dataset.recipient || "";
    if (phoneInput) phoneInput.value = dataset.phone || "";
    if (line1Input) line1Input.value = dataset.line1 || "";
    if (line2Input) line2Input.value = dataset.line2 || "";
    if (cityInput) cityInput.value = dataset.city || "";
    if (provinceInput) provinceInput.value = dataset.province || "";
    if (postalCodeInput) postalCodeInput.value = dataset.postal || "";
    if (countryInput) countryInput.value = dataset.country || "";
  }

  function syncAddressOptionCards(selectedId) {
    addressOptions.forEach((btn) => {
      const optionId = btn.dataset.addressId || "";
      btn.classList.toggle("selected", optionId === (selectedId || ""));
    });
  }

  function setAddressDrawerOpen(isOpen) {
    if (!addressInputContainer) {
      return;
    }
    addressInputContainer.classList.toggle("hidden", !isOpen);
    if (toggleAddressFormBtn) {
      toggleAddressFormBtn.setAttribute("aria-expanded", isOpen ? "true" : "false");
    }
  }

  function updateSelectedAddressSummary() {
    const selectedOption = addressSelect?.selectedOptions?.[0];
    if (selectedOption && selectedOption.value) {
      applyDatasetToAddressInputs(selectedOption.dataset);
      syncAddressOptionCards(selectedOption.value);
    } else if (addressSelect) {
      syncAddressOptionCards("");
    }
    renderSelectedAddressSummary();
  }

  function switchPaymentMode() {
    const mode = currentPaymentMethod();

    paymentRadios.forEach((radio) => {
      radio.closest(".option")?.classList.toggle("selected", radio.checked);
      radio.closest(".payment-tab-pill")?.classList.toggle("selected", radio.checked);
    });

    const codFields = document.getElementById("cod-fields");
    if (cardFields) cardFields.style.display = mode === "card" ? "flex" : "none";
    if (vnpayFields) vnpayFields.classList.toggle("hidden", mode !== "vnpay");
    if (codFields) codFields.classList.toggle("hidden", mode !== "cod");
    cardBrands?.classList.add("hidden");

    const isSepay = mode === "sepay";
    sepayAccordionCard?.classList.toggle("is-open", isSepay);

    if (primarySubmit) {
      primarySubmit.classList.toggle("hidden", isSepay);
      if (mode === "vnpay") {
        primarySubmit.textContent = "Thanh toán bằng VNPay";
      } else {
        primarySubmit.textContent = "Đặt hàng";
      }
    }

    if (isSepay) {
      ensureSepayQrInline();
    } else {
      stopSepayPolling();
    }
  }

  function showError(message) {
    if (!errorBox) {
      return;
    }
    errorBox.textContent = message;
    errorBox.style.display = "block";
  }

  function clearError() {
    if (!errorBox) {
      return;
    }
    errorBox.textContent = "";
    errorBox.style.display = "none";
    document.querySelectorAll(".input-error").forEach((el) => el.classList.remove("input-error"));
  }

  function markFieldError(inputEl) {
    if (!inputEl) {
      return;
    }
    inputEl.classList.add("input-error");
    if (addressInputContainer?.classList.contains("hidden")) {
      setAddressDrawerOpen(true);
    }
    inputEl.focus();
  }

  function validateShippingForm() {
    if (!(recipientNameInput?.value || "").trim()) {
      markFieldError(recipientNameInput);
      return "Vui lòng nhập họ tên người nhận.";
    }
    if (!(phoneInput?.value || "").trim()) {
      markFieldError(phoneInput);
      return "Vui lòng nhập số điện thoại.";
    }
    if (!(line1Input?.value || "").trim()) {
      markFieldError(line1Input);
      return "Vui lòng nhập địa chỉ giao hàng.";
    }
    if (!(cityInput?.value || "").trim()) {
      markFieldError(cityInput);
      return "Vui lòng nhập thành phố.";
    }
    if (!(countryInput?.value || "").trim()) {
      markFieldError(countryInput);
      return "Vui lòng nhập quốc gia.";
    }
    if (!terms?.checked) {
      terms?.focus();
      return "Vui lòng đọc và đồng ý với Điều khoản và Điều kiện.";
    }
    return null;
  }

  async function initiateVNPayPayment(orderId) {
    window.WaitingOverlay?.show("Đang chuyển sang cổng thanh toán VNPay...");
    const headers = {};
    if (csrfToken && csrfHeader) {
      headers[csrfHeader] = csrfToken;
    }

    const formData = new URLSearchParams();
    if (bankCodeInput?.value) {
      formData.set("bankCode", bankCodeInput.value);
    }
    formData.set("language", paymentLanguageInput?.value || "vn");

    const response = await fetch(`${ctx}/api/payments/vnpay/orders/${orderId}`, {
      method: "POST",
      headers,
      body: formData
    });

    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      window.WaitingOverlay?.hide();
      throw new Error(data.message || "Không thể tạo VNPay payment URL.");
    }
    if (!data.paymentUrl) {
      window.WaitingOverlay?.hide();
      throw new Error("VNPay payment URL không hợp lệ.");
    }

    window.location.replace(data.paymentUrl);
  }

  function stopSepayPolling() {
    if (sepayPollTimer) {
      clearInterval(sepayPollTimer);
      sepayPollTimer = null;
    }
  }

  function startSepayPolling(orderId) {
    stopSepayPolling();
    const poll = async () => {
      if (document.hidden) {
        return;
      }
      try {
        const res = await fetch(`${ctx}/api/payments/sepay/orders/${orderId}/status`);
        if (!res.ok) {
          return;
        }
        const statusData = await res.json();
        if (statusData.paid) {
          stopSepayPolling();
          if (sepayPollStatus) {
            sepayPollStatus.textContent = "Thanh toán thành công! Đang chuyển sang trang đơn hàng...";
          }
          window.WaitingOverlay?.show("Thanh toán thành công! Đang chuyển sang trang đơn hàng...");
          window.location.replace(`${ctx}/orders/${orderId}`);
          return;
        }
        if (statusData.orderStatus === "CANCELLED" || statusData.orderStatus === "PAYMENT_FAILED") {
          stopSepayPolling();
          if (sepayPollStatus) {
            sepayPollStatus.textContent = "Đơn hàng đã bị hủy hoặc hết hạn thanh toán.";
          }
        }
      } catch (_) {
        // Ignore transient network errors and retry on next tick
      }
    };
    sepayPollTimer = setInterval(poll, 3000);
  }

  function showSepayDrawerState(state, infoMsg) {
    sepayQrSkeleton?.classList.toggle("hidden", state !== "loading");
    sepayQrNeedInfo?.classList.toggle("hidden", state !== "need-info");
    sepayQrPanel?.classList.toggle("hidden", state !== "ready");
    if (state === "need-info" && sepayNeedInfoText && infoMsg) {
      sepayNeedInfoText.textContent = infoMsg;
    }
  }

  function renderSepayQrData(orderId, qrData) {
    currentSepayOrderId = orderId;
    if (sepayQrImage) sepayQrImage.src = qrData.qrUrl || "";
    if (sepayBankCode) sepayBankCode.textContent = qrData.bankCode || "-";
    if (sepayAccountNumber) sepayAccountNumber.textContent = qrData.accountNumber || "-";
    if (sepayAmount) sepayAmount.textContent = fmtAmt(qrData.amount);
    if (sepayAmountRaw) sepayAmountRaw.textContent = String(Math.round(Number(qrData.amount) || 0));
    if (sepayPaymentCode) sepayPaymentCode.textContent = qrData.paymentCode || "-";
    if (sepayPollStatus) sepayPollStatus.textContent = "Đang chờ xác nhận thanh toán...";
    if (sepayOrderLink) sepayOrderLink.href = `${ctx}/orders/${orderId}`;
    if (sepayDemoConfirmBtn) {
      sepayDemoConfirmBtn.classList.toggle("hidden", !qrData.demoMode);
      sepayDemoConfirmBtn.disabled = false;
    }
    showSepayDrawerState("ready");
    startSepayPolling(orderId);
  }

  async function initiateSepayPayment(orderId) {
    showSepayDrawerState("loading");
    const response = await fetch(`${ctx}/api/payments/sepay/orders/${orderId}/qr`);
    const qrData = await response.json().catch(() => ({}));
    if (!response.ok) {
      throw new Error(qrData.message || "Không thể tạo mã VietQR thanh toán.");
    }
    renderSepayQrData(orderId, qrData);
  }

  async function refreshSepayOrderShipping(orderId, shippingMethod) {
    try {
      const headers = { "Content-Type": "application/json" };
      if (csrfToken && csrfHeader) {
        headers[csrfHeader] = csrfToken;
      }
      const res = await fetch(`${ctx}/api/payments/sepay/orders/${orderId}/shipping`, {
        method: "PATCH",
        headers,
        body: JSON.stringify({ shippingMethod })
      });
      if (!res.ok) {
        return;
      }
      const qrData = await res.json();
      renderSepayQrData(orderId, qrData);
    } catch (_) {
      // Keep current QR if transient error
    }
  }

  async function ensureSepayQrInline() {
    clearError();
    if (sepayPreparing) {
      return;
    }

    const existingOrderId = currentSepayOrderId || (resumePaymentMethod === "sepay" ? resumeOrderId : null);
    if (existingOrderId) {
      sepayPreparing = true;
      try {
        const selectedShipping = currentShippingRadio()?.value;
        if (selectedShipping && !resumeOrderId) {
          await refreshSepayOrderShipping(existingOrderId, selectedShipping);
        } else {
          await initiateSepayPayment(existingOrderId);
        }
      } catch (err) {
        showSepayDrawerState("need-info", err?.message || "Không thể tải mã VietQR. Vui lòng thử lại.");
      } finally {
        sepayPreparing = false;
      }
      return;
    }

    const shippingMethod = currentShippingRadio()?.value;
    if (!shippingMethod) {
      showSepayDrawerState("need-info", "Vui lòng chọn phương thức vận chuyển trước khi tạo mã VietQR.");
      return;
    }

    const validationMessage = validateShippingForm();
    if (validationMessage) {
      showSepayDrawerState("need-info", validationMessage);
      return;
    }

    sepayPreparing = true;
    showSepayDrawerState("loading");
    try {
      const headers = { "Content-Type": "application/json" };
      if (csrfToken && csrfHeader) {
        headers[csrfHeader] = csrfToken;
      }
      const response = await fetch(`${ctx}/api/checkout`, {
        method: "POST",
        headers,
        body: JSON.stringify({
          couponCode: sessionStorage.getItem("appliedCouponCode") || null,
          paymentMethod: "sepay",
          shippingMethod,
          addressId: addressSelect?.value ? Number(addressSelect.value) : null,
          recipientName: (recipientNameInput?.value || "").trim(),
          phone: (phoneInput?.value || "").trim(),
          line1: (line1Input?.value || "").trim(),
          line2: (line2Input?.value || "").trim(),
          city: (cityInput?.value || "").trim(),
          province: (provinceInput?.value || "").trim(),
          postalCode: (postalCodeInput?.value || "").trim(),
          country: (countryInput?.value || "").trim(),
          note: noteInput?.value?.trim() || null
        })
      });

      const data = await response.json().catch(() => ({}));
      if (!response.ok || !data.orderId) {
        showSepayDrawerState("need-info", data.message || "Không thể khởi tạo đơn SePay.");
        return;
      }

      await initiateSepayPayment(data.orderId);
    } catch (err) {
      showSepayDrawerState("need-info", err?.message || "Không thể kết nối tới dịch vụ tạo mã VietQR.");
    } finally {
      sepayPreparing = false;
    }
  }

  async function handleSepayDemoConfirm() {
    if (!currentSepayOrderId) {
      return;
    }
    clearError();
    if (sepayDemoConfirmBtn) {
      sepayDemoConfirmBtn.disabled = true;
    }
    window.WaitingOverlay?.show("Đang giả lập xác nhận thanh toán SePay...");
    try {
      const headers = {};
      if (csrfToken && csrfHeader) {
        headers[csrfHeader] = csrfToken;
      }
      const res = await fetch(`${ctx}/api/payments/sepay/orders/${currentSepayOrderId}/demo-confirm`, {
        method: "POST",
        headers
      });
      const result = await res.json().catch(() => ({}));
      if (!res.ok || !result.success) {
        window.WaitingOverlay?.hide();
        if (sepayDemoConfirmBtn) {
          sepayDemoConfirmBtn.disabled = false;
        }
        showError(result.message || "Không thể giả lập xác nhận thanh toán.");
        return;
      }
      stopSepayPolling();
      if (sepayPollStatus) {
        sepayPollStatus.textContent = "Thanh toán thành công! Đang chuyển sang trang đơn hàng...";
      }
      window.WaitingOverlay?.show("Thanh toán thành công! Đang chuyển sang trang đơn hàng...");
      window.location.replace(`${ctx}/orders/${currentSepayOrderId}`);
    } catch (_) {
      window.WaitingOverlay?.hide();
      if (sepayDemoConfirmBtn) {
        sepayDemoConfirmBtn.disabled = false;
      }
      showError("Không thể kết nối tới dịch vụ giả lập thanh toán.");
    }
  }

  async function placeOrder() {
    clearError();

    const shippingMethod = currentShippingRadio()?.value;
    const paymentMethod = currentPaymentMethod();

    // Resuming an existing unpaid online order (from /orders/{id} -> /checkout?orderId=...)
    if (resumeOrderId) {
      if (primarySubmit) {
        primarySubmit.disabled = true;
      }
      let keepWaiting = false;
      try {
        if (resumePaymentMethod === "sepay") {
          await initiateSepayPayment(resumeOrderId);
          return;
        }
        if (resumePaymentMethod === "vnpay") {
          keepWaiting = true;
          await initiateVNPayPayment(resumeOrderId);
          return;
        }
      } catch (error) {
        keepWaiting = false;
        showError(error?.message || "Không thể tiếp tục thanh toán đơn hàng.");
      } finally {
        if (!keepWaiting) {
          window.WaitingOverlay?.hide();
        }
        if (primarySubmit) {
          primarySubmit.disabled = false;
        }
      }
      return;
    }

    if (!shippingMethod) {
      showError("Vui lòng chọn phương thức vận chuyển.");
      return;
    }

    const validationMessage = validateShippingForm();
    if (validationMessage) {
      showError(validationMessage);
      return;
    }

    if (primarySubmit) {
      primarySubmit.disabled = true;
    }

    let keepWaitingOverlay = false;
    window.WaitingOverlay?.show("Đang tạo đơn hàng...");

    try {
      const headers = { "Content-Type": "application/json" };
      if (csrfToken && csrfHeader) {
        headers[csrfHeader] = csrfToken;
      }

      const response = await fetch(`${ctx}/api/checkout`, {
        method: "POST",
        headers,
        body: JSON.stringify({
          couponCode: sessionStorage.getItem("appliedCouponCode") || null,
          paymentMethod,
          shippingMethod,
          addressId: addressSelect?.value ? Number(addressSelect.value) : null,
          recipientName: (recipientNameInput?.value || "").trim(),
          phone: (phoneInput?.value || "").trim(),
          line1: (line1Input?.value || "").trim(),
          line2: (line2Input?.value || "").trim(),
          city: (cityInput?.value || "").trim(),
          province: (provinceInput?.value || "").trim(),
          postalCode: (postalCodeInput?.value || "").trim(),
          country: (countryInput?.value || "").trim(),
          note: noteInput?.value?.trim() || null
        })
      });

      const data = await response.json().catch(() => ({}));
      if (!response.ok) {
        showError(data.message || "Không thể hoàn tất checkout.");
        return;
      }

      if (!data.paymentRequired) {
        if (!data.orderId) {
          showError("Checkout thành công nhưng không nhận được mã đơn hàng.");
          return;
        }
        keepWaitingOverlay = true;
        window.WaitingOverlay?.show("Đặt hàng thành công! Đang chuyển sang trang đơn hàng...");
        const targetUrl = `${ctx}/orders/${data.orderId}`;
        window.location.replace(targetUrl);
        return;
      }

      if (paymentMethod === "sepay") {
        await initiateSepayPayment(data.orderId);
        return;
      }

      if (paymentMethod !== "vnpay") {
        showError("Hệ thống trả về trạng thái thanh toán không phù hợp.");
        return;
      }

      if (data.paymentUrl) {
        keepWaitingOverlay = true;
        window.WaitingOverlay?.show("Đang chuyển sang cổng thanh toán VNPay...");
        window.location.replace(data.paymentUrl);
        return;
      }

      keepWaitingOverlay = true;
      await initiateVNPayPayment(data.orderId);
    } catch (error) {
      keepWaitingOverlay = false;
      showError(error?.message || "Không thể kết nối tới dịch vụ checkout. Vui lòng thử lại.");
    } finally {
      if (!keepWaitingOverlay) {
        window.WaitingOverlay?.hide();
      }
      if (primarySubmit) {
        primarySubmit.disabled = false;
      }
    }
  }

  // Mobile order summary accordion
  mobileSummaryToggle?.addEventListener("click", function () {
    if (!orderSummary) {
      return;
    }
    const expanded = orderSummary.classList.toggle("is-expanded");
    mobileSummaryToggle.setAttribute("aria-expanded", expanded ? "true" : "false");
  });

  // Fulfillment tabs (Giao hang / Nhan tai cua hang)
  fulfillmentTabs.forEach((tab) => {
    tab.addEventListener("click", function () {
      const targetMode = tab.dataset.fulfillmentTab;
      syncFulfillmentTabState(targetMode);

      if (targetMode === "pickup") {
        const pickupRadio = document.querySelector('input[name="shippingMethod"][value="PICKUP"]');
        if (pickupRadio) {
          pickupRadio.checked = true;
          updateShippingSummary();
        }
      } else {
        const current = currentShippingRadio();
        if (!current || current.value === "PICKUP") {
          const deliveryRadio =
            document.querySelector('input[name="shippingMethod"][value="STANDARD"]') ||
            document.querySelector('input[name="shippingMethod"]:not([value="PICKUP"])');
          if (deliveryRadio) {
            deliveryRadio.checked = true;
          }
        }
        updateShippingSummary();
      }
    });
  });

  // Saved address card toggle & visual picker
  toggleAddressFormBtn?.addEventListener("click", function () {
    const currentlyHidden = addressInputContainer?.classList.contains("hidden");
    setAddressDrawerOpen(Boolean(currentlyHidden));
  });

  closeAddressDrawerBtn?.addEventListener("click", function () {
    setAddressDrawerOpen(false);
  });

  addressOptions.forEach((btn) => {
    btn.addEventListener("click", function () {
      const selectedId = btn.dataset.addressId || "";
      if (addressSelect) {
        addressSelect.value = selectedId;
      }
      syncAddressOptionCards(selectedId);

      if (selectedId) {
        applyDatasetToAddressInputs(btn.dataset);
        renderSelectedAddressSummary();
        if (savedAddressCard) {
          savedAddressCard.classList.remove("hidden");
        }
        clearError();
      } else {
        applyDatasetToAddressInputs({
          recipient: "",
          phone: "",
          line1: "",
          line2: "",
          city: "",
          province: "",
          postal: "",
          country: ""
        });
        renderSelectedAddressSummary();
        setAddressDrawerOpen(true);
        recipientNameInput?.focus();
      }
    });
  });

  shippingRadios.forEach((radio) => radio.addEventListener("change", updateShippingSummary));
  paymentRadios.forEach((radio) => radio.addEventListener("change", switchPaymentMode));
  addressSelect?.addEventListener("change", updateSelectedAddressSummary);

  addressInputs.forEach((input) => {
    input?.addEventListener("input", function () {
      input.classList.remove("input-error");
      renderSelectedAddressSummary();
    });
  });

  const firstNameInput = document.getElementById("firstNameInput");
  const lastNameInput = document.getElementById("lastNameInput");
  function syncRecipientName() {
    if (recipientNameInput && firstNameInput && lastNameInput) {
      recipientNameInput.value = `${firstNameInput.value.trim()} ${lastNameInput.value.trim()}`.trim();
    }
  }
  firstNameInput?.addEventListener("input", syncRecipientName);
  lastNameInput?.addEventListener("input", syncRecipientName);

  const toggleManualAddressBtn = document.getElementById("toggleManualAddressBtn");
  const manualAddressFields = document.getElementById("manualAddressFields");
  toggleManualAddressBtn?.addEventListener("click", () => {
    manualAddressFields?.classList.toggle("is-visible");
  });

  const toggleSavedAddressesBtn = document.getElementById("toggleSavedAddressesBtn");
  const savedAddressesList = document.getElementById("savedAddressesList");
  toggleSavedAddressesBtn?.addEventListener("click", () => {
    savedAddressesList?.classList.toggle("hidden");
  });

  document.querySelectorAll(".payment-tab-pill").forEach((pill) => {
    pill.addEventListener("click", () => {
      const radio = pill.querySelector('input[type="radio"]');
      if (radio && !radio.disabled) {
        radio.checked = true;
        switchPaymentMode();
      }
    });
  });

  primarySubmit?.addEventListener("click", placeOrder);
  sepayDemoConfirmBtn?.addEventListener("click", handleSepayDemoConfirm);
  sepayRetryQrBtn?.addEventListener("click", ensureSepayQrInline);

  document.querySelectorAll(".sepay-copy-btn").forEach((btn) => {
    btn.addEventListener("click", async () => {
      const targetEl = document.getElementById(btn.dataset.copyTarget);
      const value = targetEl?.textContent?.trim();
      if (!value) {
        return;
      }
      try {
        await navigator.clipboard.writeText(value);
        const original = btn.textContent;
        btn.textContent = "Đã chép";
        setTimeout(() => {
          btn.textContent = original;
        }, 1500);
      } catch (_) {
        // Clipboard permission denied
      }
    });
  });

  window.addEventListener("beforeunload", stopSepayPolling);

  updateShippingSummary();
  updateSelectedAddressSummary();
  if (resumeOrderId && resumePaymentMethod) {
    const resumeRadio = document.querySelector(`input[name="pay-method"][value="${resumePaymentMethod}"]`);
    if (resumeRadio && !resumeRadio.disabled) {
      resumeRadio.checked = true;
    }
  }
  switchPaymentMode();
})();
