package vn.demo.nike.features.catalog.cart.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import vn.demo.nike.features.catalog.cart.service.CartService;
import vn.demo.nike.features.catalog.product.service.ProductListService;

@Controller
@RequiredArgsConstructor
public class CartPageController {
    private final CartService cartService;
    private final ProductListService productListService;

    @Value("${app.payment.cod-only-maintenance:false}")
    private boolean codOnlyMaintenance;

    @GetMapping("/cart")
    public String cartPage(Model model) {
        model.addAttribute("cart", cartService.getCurrentCart());
        model.addAttribute("recommendedProducts", productListService.getProductList(null, "newest", 0).getContent());
        model.addAttribute("codOnlyMaintenance", codOnlyMaintenance);
        return "user/cart";
    }
}
