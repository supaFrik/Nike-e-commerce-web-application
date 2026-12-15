package vn.demo.nike.features.checkout.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import vn.demo.nike.features.user.entity.Address;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.features.user.request.CurrentUserProvider;
import vn.demo.nike.features.checkout.dto.response.CheckoutPageResponse;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.features.checkout.service.CheckoutPageViewService;

import java.util.List;

@Controller
@RequiredArgsConstructor
public class CheckoutPageController {
    private final CurrentUserProvider currentUserProvider;
    private final UserRepository userRepository;
    private final CheckoutPageViewService checkoutPageViewService;

    @Value("${app.payment.cod-only-maintenance:false}")
    private boolean codOnlyMaintenance;

    @GetMapping("/checkout")
    public String checkoutPage(@RequestParam(required = false) Long orderId, Model model) {
        Long currentUserId = currentUserProvider.getCurrentUserId();

        User currentUser = userRepository.findWithAddressesById(currentUserId)
                .orElseThrow(() -> new IllegalStateException("Current user not found"));
        CheckoutPageResponse viewData = checkoutPageViewService.buildCheckoutPage(currentUserId, orderId);

        if (orderId != null && viewData.getOrder() != null && !checkoutPageViewService.isUnpaidResumable(viewData.getOrder())) {
            return "redirect:/orders/" + viewData.getOrder().getId();
        }

        if (!viewData.isHasItems() && !viewData.isOrderAccessible()) {
            return "redirect:/cart";
        }

        Address selectedAddress = currentUser.getAddress();
        List<Address> addresses = currentUser.getAddresses() == null ? List.of() : currentUser.getAddresses();

        model.addAttribute("cart", viewData.getCart());
        model.addAttribute("checkoutOrder", viewData.isOrderAccessible() ? viewData.getOrder() : null);
        model.addAttribute("resumeOrderId", viewData.isOrderAccessible() && viewData.getOrder() != null ? viewData.getOrder().getId() : null);
        model.addAttribute("resumePaymentMethod", viewData.isOrderAccessible() && viewData.getOrder() != null && viewData.getOrder().getPaymentMethod() != null
                ? viewData.getOrder().getPaymentMethod().name().toLowerCase()
                : "");
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("addresses", addresses);
        model.addAttribute("selectedAddress", selectedAddress);
        model.addAttribute("shippingMethods", ShippingMethod.available());
        model.addAttribute("selectedShippingMethod", viewData.getSelectedShippingMethod());
        model.addAttribute("currentStep", 2);
        model.addAttribute("hasItems", viewData.isHasItems());
        model.addAttribute("orderAccessible", viewData.isOrderAccessible());
        model.addAttribute("codOnlyMaintenance", codOnlyMaintenance);

        return "user/checkout";
    }
}
