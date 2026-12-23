package vn.demo.nike.features.checkout.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.demo.nike.features.catalog.product.entity.Product;
import vn.demo.nike.features.catalog.product.entity.ProductColor;
import vn.demo.nike.features.catalog.product.entity.ProductVariant;
import vn.demo.nike.features.catalog.product.service.ProductInventoryService;
import vn.demo.nike.features.user.entity.Address;
import vn.demo.nike.features.user.entity.User;
import vn.demo.nike.features.user.repository.AddressRepository;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.features.user.request.CurrentUserProvider;
import vn.demo.nike.features.catalog.cart.entity.CartItem;
import vn.demo.nike.features.catalog.cart.repository.CartItemRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.entity.OrderItem;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.features.checkout.model.CheckoutItemSnapshot;
import vn.demo.nike.features.checkout.dto.request.PlaceCheckoutRequest;
import vn.demo.nike.features.checkout.dto.response.CheckoutInitiationResponse;
import vn.demo.nike.features.checkout.exception.InvalidCheckoutRequestException;
import vn.demo.nike.features.checkout.exception.UnauthenticatedCheckoutException;
import vn.demo.nike.features.coupon.dto.request.ApplyCouponRequest;
import vn.demo.nike.features.coupon.dto.response.CouponCalculationResponse;
import vn.demo.nike.features.coupon.service.CouponService;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.service.OrderPricingCalculator;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;
import vn.demo.nike.shared.util.StringUtil;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Service
public class CheckoutService {

    private final CartItemRepository cartItemRepository;
    private final ProductInventoryService productInventoryService;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;
    private final CurrentUserProvider currentUserProvider;
    private final AddressRepository addressRepository;
    private final OrderPricingCalculator orderPricingCalculator;
    private final CouponService couponService;

    @Value("${app.payment.cod-only-maintenance:false}")
    private boolean codOnlyMaintenance;

    @Autowired
    public CheckoutService(CartItemRepository cartItemRepository,
                           ProductInventoryService productInventoryService,
                           OrderRepository orderRepository,
                           UserRepository userRepository,
                           CurrentUserProvider currentUserProvider,
                           AddressRepository addressRepository,
                           OrderPricingCalculator orderPricingCalculator,
                           CouponService couponService) {
        this.cartItemRepository = cartItemRepository;
        this.productInventoryService = productInventoryService;
        this.orderRepository = orderRepository;
        this.userRepository = userRepository;
        this.currentUserProvider = currentUserProvider;
        this.addressRepository = addressRepository;
        this.orderPricingCalculator = orderPricingCalculator;
        this.couponService = couponService;
    }

    public CheckoutService(CartItemRepository cartItemRepository,
                           ProductInventoryService productInventoryService,
                           OrderRepository orderRepository,
                           UserRepository userRepository,
                           CurrentUserProvider currentUserProvider,
                           AddressRepository addressRepository) {
        this(
                cartItemRepository,
                productInventoryService,
                orderRepository,
                userRepository,
                currentUserProvider,
                addressRepository,
                new OrderPricingCalculator(),
                null
        );
    }

    @Transactional
    public CheckoutInitiationResponse placeOrder(PlaceCheckoutRequest request) {
        if (request == null) {
            throw new InvalidCheckoutRequestException("Request must not be null");
        }

        User user = requireCurrentUser();
        ShippingMethod shippingMethod = resolveShippingMethod(request);
        Address shippingAddress = resolveShippingAddress(user, request);

        List<CartItem> cartItems = loadCartItems(user.getId());
        List<CheckoutItemSnapshot> snapshots = buildOrderItemSnapshots(cartItems);

        BigDecimal subtotal = calculateSubtotal(snapshots);

        PaymentMethod paymentMethod = resolvePaymentMethod(request);
        CouponCalculationResponse couponCalculation = calculateCoupon(request.getCouponCode(), subtotal);
        BigDecimal discount = couponCalculation != null ? couponCalculation.discountAmount() : BigDecimal.ZERO;

        Order order = createOrder(user, shippingMethod, shippingAddress, subtotal, discount, paymentMethod);
        order.setCouponCode(couponCalculation != null ? couponCalculation.code() : null);

        attachOrderItems(order, snapshots);

        if (shouldFinalizeCartImmediately(paymentMethod)) {
            deductStock(cartItems);
        }

        Order savedOrder = orderRepository.save(order);

        if (couponCalculation != null && couponService != null) {
            couponService.markCouponAsUsed(couponCalculation.code());
        }

        if (shouldFinalizeCartImmediately(paymentMethod)) {
            clearCart(cartItems);
        }

        return handleCheckoutCompletion(savedOrder, snapshots);
    }

    private CouponCalculationResponse calculateCoupon(String couponCode, BigDecimal subtotal) {
        if (StringUtil.isBlank(couponCode)) {
            return null;
        }
        if (couponService == null) {
            throw new InvalidCheckoutRequestException("Coupon service is unavailable");
        }
        return couponService.applyCoupon(new ApplyCouponRequest(couponCode.trim(), subtotal));
    }

    private boolean shouldFinalizeCartImmediately(PaymentMethod paymentMethod) {
        return paymentMethod.finalizesImmediatelyAtCheckout();
    }

    private PaymentMethod resolvePaymentMethod(PlaceCheckoutRequest request) {
        if (request.getPaymentMethod() == null || StringUtil.isBlank(request.getPaymentMethod())) {
            throw new InvalidCheckoutRequestException("Payment method is required");
        }

        try {
            PaymentMethod method = PaymentMethod.valueOf(request.getPaymentMethod().trim().toUpperCase());
            if (method.isUnderMaintenance()) {
                throw new InvalidCheckoutRequestException(
                        "Phương thức thanh toán này hiện đang bảo trì. Vui lòng chọn Chuyển khoản VietQR (SePay), VNPay hoặc COD."
                );
            }
            if (codOnlyMaintenance && method.requiresOnlinePayment()) {
                throw new InvalidCheckoutRequestException(
                        "Các cổng thanh toán trực tuyến đang bảo trì nâng cấp. Vui lòng chọn Thanh toán khi nhận hàng (COD)."
                );
            }
            return method;
        } catch (IllegalArgumentException ex) {
            throw new InvalidCheckoutRequestException("Invalid payment method: " + request.getPaymentMethod());
        }
    }

    private CheckoutInitiationResponse handleCheckoutCompletion(Order order, List<CheckoutItemSnapshot> snapshots) {
        int itemCount = snapshots.stream()
                .map(CheckoutItemSnapshot::getQuantity)
                .filter(quantity -> quantity != null)
                .mapToInt(Integer::intValue)
                .sum();
        boolean paymentRequired = order.getPaymentMethod() != null && order.getPaymentMethod().requiresOnlinePayment();
        return new CheckoutInitiationResponse(
                order.getId(),
                itemCount,
                order.getSubtotal(),
                order.getShippingCost(),
                order.getDiscount(),
                order.getTotal(),
                order.getOrderStatus(),
                order.getPaymentMethod(),
                paymentRequired,
                null,
                null,
                snapshots
        );
    }

    private User requireCurrentUser() {
        Long currentUserId = currentUserProvider.getCurrentUserId();
        if (currentUserId == null) {
            throw new UnauthenticatedCheckoutException();
        }
        return userRepository.findWithAddressesById(currentUserId).orElseThrow(UnauthenticatedCheckoutException::new);
    }

    private ShippingMethod resolveShippingMethod(PlaceCheckoutRequest request) {
        if (request.getShippingMethod() == null || StringUtil.isBlank(request.getShippingMethod())) {
            return ShippingMethod.STANDARD;
        }

        try {
            return ShippingMethod.valueOf(request.getShippingMethod().trim().toUpperCase());
        } catch (IllegalArgumentException ex) {
            throw new InvalidCheckoutRequestException(
                    "Invalid shipping method: " + request.getShippingMethod()
            );
        }
    }

    private Address resolveShippingAddress(User user, PlaceCheckoutRequest request) {
        Long addressId = request.getAddressId();
        Address address;

        if (addressId != null) {
            address = addressRepository
                    .findByIdAndUser_Id(addressId, user.getId())
                    .orElseThrow(() -> new InvalidCheckoutRequestException("Address does not belong to user"));
        } else {
            address = addressRepository
                    .findByUser_IdAndPrimaryAddressTrue(user.getId())
                    .orElseGet(() -> user.getAddress());
        }

        if (address == null) {
            address = new Address();
            address.setUser(user);
            address.setPrimaryAddress(user.getAddresses() == null || user.getAddresses().isEmpty());
        }

        applyShippingDetails(address, request);
        return addressRepository.save(address);
    }

    private List<CartItem> loadCartItems(Long userId) {
        List<CartItem> cartItems = cartItemRepository.findByUser_Id(userId);
        if (cartItems == null || cartItems.isEmpty()) {
            throw new InvalidCheckoutRequestException("Cart is empty");
        }
        return cartItems;
    }

    private List<CheckoutItemSnapshot> buildOrderItemSnapshots(List<CartItem> cartItems) {
        if (cartItems == null || cartItems.isEmpty()) {
            throw new InvalidCheckoutRequestException("No cartItems found for user");
        }

        List<CheckoutItemSnapshot> orderItemSnapshots = new ArrayList<>();
        for (CartItem cartItem : cartItems) {
            Long variantId = cartItem.getVariant().getId();
            ProductVariant variant = productInventoryService.lockPurchasableVariantForCheckout(variantId, cartItem.getQuantity());
            ProductColor color = variant.getColor();
            Product product = color.getProduct();
            BigDecimal unitPrice = resolveCurrentPrice(cartItem);
            BigDecimal lineTotal = unitPrice.multiply(BigDecimal.valueOf(cartItem.getQuantity()));

            CheckoutItemSnapshot orderItemSnapshot = new CheckoutItemSnapshot(
                    product.getId(),
                    variant.getId(),
                    variant.getSku(),
                    product.getName(),
                    variant.getSize(),
                    color.getColorName(),
                    unitPrice,
                    cartItem.getQuantity(),
                    lineTotal
            );
            orderItemSnapshots.add(orderItemSnapshot);
        }
        return orderItemSnapshots;
    }

    private BigDecimal resolveCurrentPrice(CartItem cartItem) {
        ProductVariant variant = cartItem.getVariant();
        ProductColor color = variant.getColor();
        Product product = color.getProduct();

        return product.getSalePrice() != null ? product.getSalePrice() : product.getPrice();
    }

    private void applyShippingDetails(Address address, PlaceCheckoutRequest request) {
        String recipientName = StringUtil.trimToNull(request.getRecipientName());
        if (recipientName == null) throw new InvalidCheckoutRequestException("Recipient name is required");
        String phone = StringUtil.trimToNull(request.getPhone());
        if (phone == null) throw new InvalidCheckoutRequestException("Phone is required");
        String line1 = StringUtil.trimToNull(request.getLine1());
        if (line1 == null) throw new InvalidCheckoutRequestException("Address is required");
        String city = StringUtil.trimToNull(request.getCity());
        if (city == null) throw new InvalidCheckoutRequestException("City is required");
        String country = StringUtil.trimToNull(request.getCountry());
        if (country == null) throw new InvalidCheckoutRequestException("Country is required");

        address.setRecipientName(recipientName);
        address.setPhone(phone);
        address.setLine1(line1);
        address.setLine2(StringUtil.trimToNull(request.getLine2()));
        address.setCity(city);
        address.setProvince(StringUtil.trimToNull(request.getProvince()));
        address.setPostalCode(StringUtil.trimToNull(request.getPostalCode()));
        address.setCountry(country);
    }

    private BigDecimal calculateSubtotal(List<CheckoutItemSnapshot> snapshots) {
        if (snapshots == null || snapshots.isEmpty()) {
            throw new InvalidCheckoutRequestException("No cart items found for user");
        }

        BigDecimal subtotal = BigDecimal.ZERO;

        for (CheckoutItemSnapshot snapshot : snapshots) {
            if (snapshot.getLineTotal() == null) {
                throw new InvalidCheckoutRequestException("Line total is null");
            }
            subtotal = subtotal.add(snapshot.getLineTotal());

        }
        return subtotal;
    }

    private Order createOrder(User user, ShippingMethod shippingMethod, Address shippingAddress, BigDecimal subtotal, BigDecimal discount, PaymentMethod paymentMethod) {
        if (user == null) {
            throw new InvalidCheckoutRequestException("User must not be null");
        }

        if (shippingMethod == null) {
            throw new InvalidCheckoutRequestException("Shipping method must not be null");
        }

        if (shippingAddress == null) {
            throw new InvalidCheckoutRequestException("Shipping address must not be null");
        }

        if (subtotal == null || subtotal.compareTo(BigDecimal.ZERO) < 0) {
            throw new InvalidCheckoutRequestException("Invalid subtotal");
        }

        if (discount == null || discount.compareTo(BigDecimal.ZERO) < 0) {
            throw new InvalidCheckoutRequestException("Invalid discount");
        }

        OrderPricingCalculator.PricingBreakdown pricing = orderPricingCalculator.calculatePricing(
                shippingMethod,
                subtotal,
                discount
        );

        if (pricing.total().compareTo(BigDecimal.ZERO) < 0) {
            throw new InvalidCheckoutRequestException("Total amount cannot be negative");
        }

        Order order = new Order();
        order.setUser(user);
        order.setShippingMethod(shippingMethod);
        order.setShippingRecipientName(shippingAddress.getRecipientName());
        order.setShippingPhone(shippingAddress.getPhone());
        order.setShippingLine1(shippingAddress.getLine1());
        order.setShippingLine2(shippingAddress.getLine2());
        order.setShippingCity(shippingAddress.getCity());
        order.setShippingProvince(shippingAddress.getProvince());
        order.setShippingPostalCode(shippingAddress.getPostalCode());
        order.setShippingCountry(shippingAddress.getCountry());
        order.setShippingCost(pricing.shippingCost());
        order.setDiscount(discount);
        order.setSubtotal(subtotal);
        order.setTotal(pricing.total());
        order.setPaymentMethod(paymentMethod);
        order.setOrderStatus(resolveInitialOrderStatus(paymentMethod));

        return order;
    }

    private OrderStatus resolveInitialOrderStatus(PaymentMethod paymentMethod) {
        return paymentMethod.finalizesImmediatelyAtCheckout()
                ? OrderStatus.PROCESSING
                : OrderStatus.PENDING_PAYMENT;
    }

    private void attachOrderItems(Order order, List<CheckoutItemSnapshot> snapshots) {
        if (order == null || snapshots == null || snapshots.isEmpty()) {
            throw new InvalidCheckoutRequestException("No order items found for user");
        }

        if (order.getItems() == null) {
            order.setItems(new ArrayList<>());
        }

        for (CheckoutItemSnapshot snapshot : snapshots) {
            OrderItem orderItem = toOrderItem(order, snapshot);
            order.getItems().add(orderItem);
        }
    }

    private OrderItem toOrderItem(Order order, CheckoutItemSnapshot snapshot) {
        if (order == null || snapshot == null) {
            throw new InvalidCheckoutRequestException("Snapshot must not be null");
        }

        OrderItem orderItem = new OrderItem();
        orderItem.setOrder(order);
        orderItem.setProductId(snapshot.getProductId());
        orderItem.setVariantId(snapshot.getVariantId());
        orderItem.setSku(snapshot.getSku());

        orderItem.setProductName(snapshot.getProductName());
        orderItem.setSize(snapshot.getSize());
        orderItem.setColor(snapshot.getColor());
        orderItem.setUnitPrice(snapshot.getUnitPrice());
        orderItem.setQuantity(snapshot.getQuantity());
        orderItem.setLineTotal(snapshot.getLineTotal());

        return orderItem;
    }

    private void deductStock(List<CartItem> cartItems) {
        for (CartItem cartItem : cartItems) {
            ProductVariant updated = productInventoryService.deductVariantStockForCheckout(
                    cartItem.getVariant().getId(),
                    cartItem.getQuantity()
            );
            cartItem.setVariant(updated);
        }
    }

    private void clearCart(List<CartItem> cartItems) {
        if (cartItems == null || cartItems.isEmpty()) {
            throw new InvalidCheckoutRequestException("No cart items found for user");
        }

        cartItemRepository.deleteAll(cartItems);
    }
}
