package vn.demo.nike.features.ai;

import jakarta.servlet.FilterChain;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.ai.config.AiProperties;
import vn.demo.nike.features.ai.mcp.AiMcpToolService;
import vn.demo.nike.features.ai.mcp.dto.AiToolDtos.OrderSummaryDto;
import vn.demo.nike.features.ai.security.AiInternalServiceAuthFilter;
import vn.demo.nike.features.ai.security.AiInternalTokenService;
import vn.demo.nike.features.catalog.cart.service.CartService;
import vn.demo.nike.features.catalog.product.repository.ProductRepository;
import vn.demo.nike.features.coupon.repository.CouponRepository;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.enums.OrderStatus;
import vn.demo.nike.features.order.enums.ShippingMethod;
import vn.demo.nike.features.order.repository.OrderRepository;
import vn.demo.nike.features.user.repository.UserRepository;
import vn.demo.nike.infras.payment.common.enums.PaymentMethod;
import vn.demo.nike.infras.payment.common.repository.PaymentTransactionRepository;
import vn.demo.nike.shared.exception.GlobalExceptionHandler;
import vn.demo.nike.shared.dto.ErrorResponse;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class AiInternalSecurityAndMcpTest {

    private final AiProperties testProps = new AiProperties(
            "http://localhost:8090",
            "test-internal-service-token-12345",
            "test-ai-internal-jwt-secret-at-least-32-chars-long",
            60,
            5000
    );

    @Test
    void internalTokenServiceMintsScopedAudienceAndValidates() {
        AiInternalTokenService service = new AiInternalTokenService(testProps);
        String token = service.mintCallerToken(101L, List.of("ROLE_USER"), "sess-1");

        Jwt decoded = service.getInternalDecoder().decode(token);
        assertEquals("101", decoded.getSubject());
        assertEquals(AiInternalTokenService.INTERNAL_ISSUER, decoded.getClaimAsString("iss"));
        assertTrue(decoded.getAudience().contains(AiInternalTokenService.INTERNAL_AUDIENCE));
        assertEquals(List.of("ROLE_USER"), decoded.getClaimAsStringList("roles"));
        assertNotNull(decoded.getId());
    }

    @Test
    void internalServiceAuthFilterRejectsMissingOrWrongToken() throws Exception {
        AiInternalServiceAuthFilter filter = new AiInternalServiceAuthFilter(testProps);
        FilterChain chain = mock(FilterChain.class);

        MockHttpServletRequest badReq = new MockHttpServletRequest();
        badReq.addHeader(AiInternalServiceAuthFilter.HEADER_INTERNAL_SERVICE_TOKEN, "wrong-token");
        MockHttpServletResponse badRes = new MockHttpServletResponse();
        filter.doFilter(badReq, badRes, chain);

        assertEquals(401, badRes.getStatus());
        verify(chain, never()).doFilter(any(), any());

        MockHttpServletRequest goodReq = new MockHttpServletRequest();
        goodReq.addHeader(AiInternalServiceAuthFilter.HEADER_INTERNAL_SERVICE_TOKEN, testProps.internalServiceToken());
        MockHttpServletResponse goodRes = new MockHttpServletResponse();
        filter.doFilter(goodReq, goodRes, chain);

        assertEquals(200, goodRes.getStatus());
        verify(chain, times(1)).doFilter(goodReq, goodRes);
    }

    @Test
    void userCannotReadAnotherUsersOrderReturnsUniform404() {
        OrderRepository orderRepo = mock(OrderRepository.class);
        AiMcpToolService mcpService = new AiMcpToolService(
                mock(ProductRepository.class),
                orderRepo,
                mock(PaymentTransactionRepository.class),
                mock(CouponRepository.class),
                mock(UserRepository.class),
                mock(CartService.class)
        );

        when(orderRepo.findByIdAndUser_Id(9999L, 101L)).thenReturn(Optional.empty());
        when(orderRepo.existsById(9999L)).thenReturn(true);

        ResponseStatusException ex = assertThrows(
                ResponseStatusException.class,
                () -> mcpService.getOrderStatus(9999L, 101L, false)
        );
        assertEquals(HttpStatus.NOT_FOUND, ex.getStatusCode());
    }

    @Test
    void responseStatusExceptionPreservesHttpStatus() {
        GlobalExceptionHandler handler = new GlobalExceptionHandler();
        var response = handler.responseStatusException(new ResponseStatusException(HttpStatus.CONFLICT, "stale"));
        assertEquals(409, response.getStatusCode().value());
        assertEquals("stale", response.getBody().message());
    }
    @Test
    void adminCanReadAnyOrderStatus() {
        OrderRepository orderRepo = mock(OrderRepository.class);
        AiMcpToolService mcpService = new AiMcpToolService(
                mock(ProductRepository.class),
                orderRepo,
                mock(PaymentTransactionRepository.class),
                mock(CouponRepository.class),
                mock(UserRepository.class),
                mock(CartService.class)
        );

        Order order = Order.builder()
                .orderStatus(OrderStatus.SHIPPING)
                .shippingMethod(ShippingMethod.STANDARD)
                .paymentMethod(PaymentMethod.COD)
                .subtotal(new BigDecimal("2500000"))
                .shippingCost(BigDecimal.ZERO)
                .discount(BigDecimal.ZERO)
                .total(new BigDecimal("2500000"))
                .items(List.of())
                .build();
        order.setId(9999L);

        when(orderRepo.findWithDetailsById(9999L)).thenReturn(Optional.of(order));

        OrderSummaryDto dto = mcpService.getOrderStatus(9999L, 1L, true);
        assertEquals(9999L, dto.orderId());
        assertEquals("SHIPPING", dto.status());
        assertEquals(new BigDecimal("2500000"), dto.total());
    }
}
