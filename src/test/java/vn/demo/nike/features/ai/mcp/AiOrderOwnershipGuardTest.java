package vn.demo.nike.features.ai.mcp;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import vn.demo.nike.features.order.entity.Order;
import vn.demo.nike.features.order.repository.OrderRepository;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class AiOrderOwnershipGuardTest {

    @Test
    void adminLoadsOrderDirectlyWithoutOwnerRestriction() {
        OrderRepository orderRepo = mock(OrderRepository.class);
        AiOrderOwnershipGuard guard = new AiOrderOwnershipGuard(orderRepo);
        Order order = new Order();
        order.setId(50L);

        when(orderRepo.findWithDetailsById(50L)).thenReturn(Optional.of(order));

        Order loaded = guard.loadAuthorizedOrder(50L, 1L, true, "get_order_status");
        assertSame(order, loaded);
        verify(orderRepo, never()).findByIdAndUser_Id(anyLong(), anyLong());
    }

    @Test
    void customerLoadsOwnOrderSuccessfully() {
        OrderRepository orderRepo = mock(OrderRepository.class);
        AiOrderOwnershipGuard guard = new AiOrderOwnershipGuard(orderRepo);
        Order order = new Order();
        order.setId(51L);

        when(orderRepo.findByIdAndUser_Id(51L, 101L)).thenReturn(Optional.of(order));

        Order loaded = guard.loadAuthorizedOrder(51L, 101L, false, "get_order_status");
        assertSame(order, loaded);
    }

    @Test
    void customerAccessingForeignOrderReceivesUniform404AndChecksExistenceForAudit() {
        OrderRepository orderRepo = mock(OrderRepository.class);
        AiOrderOwnershipGuard guard = new AiOrderOwnershipGuard(orderRepo);

        when(orderRepo.findByIdAndUser_Id(52L, 101L)).thenReturn(Optional.empty());
        when(orderRepo.existsById(52L)).thenReturn(true);

        ResponseStatusException ex = assertThrows(
                ResponseStatusException.class,
                () -> guard.loadAuthorizedOrder(52L, 101L, false, "get_order_status")
        );
        assertEquals(HttpStatus.NOT_FOUND, ex.getStatusCode());
        verify(orderRepo, times(1)).existsById(52L);
    }
}
