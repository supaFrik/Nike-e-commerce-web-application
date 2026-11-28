package vn.demo.nike.features.coupon.controller;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.demo.nike.features.coupon.dto.request.ApplyCouponRequest;
import vn.demo.nike.features.coupon.dto.request.CouponCreateRequest;
import vn.demo.nike.features.coupon.dto.response.AdminCouponResponse;
import vn.demo.nike.features.coupon.dto.response.CouponCalculationResponse;
import vn.demo.nike.features.coupon.dto.response.CouponResponse;
import vn.demo.nike.features.coupon.service.CouponService;

import java.util.List;

@RestController
@RequestMapping("/api/coupons")
@RequiredArgsConstructor
public class CouponController {

    private final CouponService couponService;

    @PostMapping("/apply")
    public ResponseEntity<CouponCalculationResponse> applyCoupon(
            @Valid @RequestBody ApplyCouponRequest request
    ) {
        return ResponseEntity.ok(couponService.applyCoupon(request));
    }

    @GetMapping("/admin/list")
    public ResponseEntity<List<AdminCouponResponse>> listAdminCoupons() {
        return ResponseEntity.ok(couponService.listAllCoupons());
    }

    @PostMapping("/admin/create")
    public ResponseEntity<CouponResponse> createCoupon(
            @Valid @RequestBody CouponCreateRequest request
    ) {
        return ResponseEntity.ok(couponService.createCoupon(request));
    }

    @PatchMapping("/admin/{id}/toggle-active")
    public ResponseEntity<AdminCouponResponse> toggleActive(@PathVariable Long id) {
        return ResponseEntity.ok(couponService.toggleCouponActive(id));
    }

    @DeleteMapping("/admin/{id}")
    public ResponseEntity<Void> deleteCoupon(@PathVariable Long id) {
        couponService.deleteCoupon(id);
        return ResponseEntity.noContent().build();
    }
}
