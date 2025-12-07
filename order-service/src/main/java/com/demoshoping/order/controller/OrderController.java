package com.demoshoping.order.controller;

import com.demoshoping.order.dto.OrderDto;
import com.demoshoping.order.dto.PlaceOrderRequest;
import com.demoshoping.order.service.OrderService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class OrderController {

    private final OrderService orderService;

    @PostMapping
    public ResponseEntity<?> placeOrder(
            @RequestHeader("X-User-Id") Long userId,
            @Valid @RequestBody PlaceOrderRequest request) {
        try {
            OrderDto order = orderService.placeOrder(userId, request);
            return ResponseEntity.status(HttpStatus.CREATED).body(Map.of(
                    "success", true,
                    "data", order,
                    "message", "Order placed successfully"
            ));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "error", e.getMessage()
            ));
        }
    }

    @GetMapping
    public ResponseEntity<?> getUserOrders(
            @RequestHeader("X-User-Id") Long userId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        Page<OrderDto> orders = orderService.getUserOrders(userId, pageable);

        return ResponseEntity.ok(Map.of(
                "success", true,
                "data", Map.of(
                        "content", orders.getContent(),
                        "totalElements", orders.getTotalElements(),
                        "totalPages", orders.getTotalPages(),
                        "currentPage", orders.getNumber()
                )
        ));
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getOrderById(
            @RequestHeader("X-User-Id") Long userId,
            @PathVariable Long id) {
        try {
            OrderDto order = orderService.getOrderById(userId, id);
            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", order
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of(
                    "success", false,
                    "error", e.getMessage()
            ));
        }
    }

    @PutMapping("/{id}/cancel")
    public ResponseEntity<?> cancelOrder(
            @RequestHeader("X-User-Id") Long userId,
            @PathVariable Long id) {
        try {
            OrderDto order = orderService.cancelOrder(userId, id);
            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", order,
                    "message", "Order cancelled successfully"
            ));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "error", e.getMessage()
            ));
        }
    }

    @GetMapping("/{id}/status")
    public ResponseEntity<?> getOrderStatus(
            @RequestHeader("X-User-Id") Long userId,
            @PathVariable Long id) {
        try {
            OrderDto order = orderService.getOrderById(userId, id);
            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", Map.of(
                            "orderId", order.getId(),
                            "orderNumber", order.getOrderNumber(),
                            "status", order.getStatus()
                    )
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of(
                    "success", false,
                    "error", e.getMessage()
            ));
        }
    }
}
