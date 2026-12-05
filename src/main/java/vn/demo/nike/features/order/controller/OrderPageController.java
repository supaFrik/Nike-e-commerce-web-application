package vn.demo.nike.features.order.controller;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import vn.demo.nike.features.user.request.CurrentUserProvider;
import vn.demo.nike.features.order.service.OrderPageViewService;

import vn.demo.nike.features.user.repository.UserRepository;

@Controller
@Slf4j
@RequiredArgsConstructor
@RequestMapping("/orders")
public class OrderPageController {
    private final CurrentUserProvider currentUserProvider;
    private final OrderPageViewService orderPageViewService;
    private final UserRepository userRepository;

    @GetMapping({"", "/"})
    public String listOrders() {
        return "redirect:/profile?tab=orders";
    }

    @GetMapping("/{id}")
    public String viewOrder(@PathVariable Long id, Model model) {
        Long currentUserId = currentUserProvider.getCurrentUserId();

        log.info("Order page request orderId={}, currentUserId={}", id, currentUserId);

        userRepository.findById(currentUserId).ifPresent(user -> model.addAttribute("currentUser", user));
        model.addAttribute("orderPage", orderPageViewService.getOrderPage(id, currentUserId));
        model.addAttribute("orderDetailPath", "/orders/" + id);
        model.addAttribute("currentStep", 3);
        model.addAttribute("orderAccessible", true);
        model.addAttribute("hasItems", false);
        return "user/order";
    }
}
