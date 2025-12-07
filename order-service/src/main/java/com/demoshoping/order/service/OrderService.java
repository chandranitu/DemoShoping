package com.demoshoping.order.service;

import com.demoshoping.order.dto.*;
import com.demoshoping.order.model.Order;
import com.demoshoping.order.model.OrderItem;
import com.demoshoping.order.model.Payment;
import com.demoshoping.order.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.reactive.function.client.WebClient;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;
    private final WebClient.Builder webClientBuilder;

    @Transactional
    public OrderDto placeOrder(Long userId, PlaceOrderRequest request) {
        // Get cart items from shopping service
        List<CartItemDto> cartItems = getCartItems(userId);

        if (cartItems.isEmpty()) {
            throw new RuntimeException("Cart is empty");
        }

        // Calculate total amount
        BigDecimal totalAmount = cartItems.stream()
                .map(item -> item.getProduct().getPrice()
                        .multiply(BigDecimal.valueOf(item.getQuantity())))
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        // Create order
        Order order = new Order();
        order.setOrderNumber("ORD-" + LocalDateTime.now().getYear() + "-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        order.setUserId(userId);
        order.setTotalAmount(totalAmount);
        order.setStatus("PENDING");
        order.setShippingAddress(request.getShippingAddress().toString());

        // Create order items (make order effectively final for lambda)
        final Order finalOrder = order;
        List<OrderItem> orderItems = cartItems.stream()
                .map(cartItem -> {
                    OrderItem item = new OrderItem();
                    item.setOrder(finalOrder);
                    item.setProductId(cartItem.getProduct().getId());
                    item.setProductName(cartItem.getProduct().getName());
                    item.setQuantity(cartItem.getQuantity());
                    item.setPrice(cartItem.getProduct().getPrice());
                    item.setSubtotal(cartItem.getProduct().getPrice()
                            .multiply(BigDecimal.valueOf(cartItem.getQuantity())));
                    return item;
                })
                .collect(Collectors.toList());

        order.setItems(orderItems);

        // Create payment
        Payment payment = new Payment();
        payment.setOrder(order);
        payment.setAmount(totalAmount);
        payment.setPaymentMethod(request.getPaymentMethod());
        payment.setStatus("COMPLETED"); // Simplified - in production, integrate with payment gateway
        payment.setTransactionId("TXN-" + UUID.randomUUID().toString());
        order.setPayment(payment);

        // Save order
        order = orderRepository.save(order);

        // Clear cart (call shopping service)
        clearCart(userId);

        return mapToDto(order);
    }

    @Transactional(readOnly = true)
    public Page<OrderDto> getUserOrders(Long userId, Pageable pageable) {
        return orderRepository.findByUserId(userId, pageable)
                .map(this::mapToDto);
    }

    @Transactional(readOnly = true)
    public OrderDto getOrderById(Long userId, Long orderId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new RuntimeException("Order not found"));

        if (!order.getUserId().equals(userId)) {
            throw new RuntimeException("Unauthorized");
        }

        return mapToDto(order);
    }

    @Transactional
    public OrderDto cancelOrder(Long userId, Long orderId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new RuntimeException("Order not found"));

        if (!order.getUserId().equals(userId)) {
            throw new RuntimeException("Unauthorized");
        }

        if (order.getStatus().equals("SHIPPED") || order.getStatus().equals("DELIVERED")) {
            throw new RuntimeException("Cannot cancel order in current status");
        }

        order.setStatus("CANCELLED");
        order.setUpdatedAt(LocalDateTime.now());
        order = orderRepository.save(order);

        return mapToDto(order);
    }

    private List<CartItemDto> getCartItems(Long userId) {
        try {
            Map response = webClientBuilder.build()
                    .get()
                    .uri("http://shopping-service/api/shopping/cart")
                    .header("X-User-Id", userId.toString())
                    .retrieve()
                    .bodyToMono(Map.class)
                    .block();

            if (response != null && (Boolean) response.get("success")) {
                Map<String, Object> data = (Map<String, Object>) response.get("data");
                List<Map<String, Object>> items = (List<Map<String, Object>>) data.get("items");
                
                return items.stream().map(item -> {
                    CartItemDto dto = new CartItemDto();
                    dto.setQuantity((Integer) item.get("quantity"));
                    
                    Map<String, Object> productMap = (Map<String, Object>) item.get("product");
                    ProductDto productDto = new ProductDto();
                    productDto.setId(((Number) productMap.get("id")).longValue());
                    productDto.setName((String) productMap.get("name"));
                    productDto.setPrice(new BigDecimal(productMap.get("price").toString()));
                    
                    dto.setProduct(productDto);
                    return dto;
                }).collect(Collectors.toList());
            }
            return List.of();
        } catch (Exception e) {
            throw new RuntimeException("Failed to get cart items: " + e.getMessage());
        }
    }

    private void clearCart(Long userId) {
        try {
            webClientBuilder.build()
                    .delete()
                    .uri("http://shopping-service/api/shopping/cart")
                    .header("X-User-Id", userId.toString())
                    .retrieve()
                    .toBodilessEntity()
                    .block();
        } catch (Exception e) {
            // Log error but don't fail order
            System.err.println("Failed to clear cart: " + e.getMessage());
        }
    }

    private OrderDto mapToDto(Order order) {
        OrderDto dto = new OrderDto();
        dto.setId(order.getId());
        dto.setOrderNumber(order.getOrderNumber());
        dto.setUserId(order.getUserId());
        dto.setTotalAmount(order.getTotalAmount());
        dto.setStatus(order.getStatus());
        dto.setShippingAddress(order.getShippingAddress());
        dto.setCreatedAt(order.getCreatedAt());

        List<OrderItemDto> itemDtos = order.getItems().stream()
                .map(this::mapItemToDto)
                .collect(Collectors.toList());
        dto.setItems(itemDtos);

        if (order.getPayment() != null) {
            PaymentDto paymentDto = new PaymentDto();
            paymentDto.setId(order.getPayment().getId());
            paymentDto.setAmount(order.getPayment().getAmount());
            paymentDto.setPaymentMethod(order.getPayment().getPaymentMethod());
            paymentDto.setStatus(order.getPayment().getStatus());
            paymentDto.setTransactionId(order.getPayment().getTransactionId());
            dto.setPayment(paymentDto);
        }

        return dto;
    }

    private OrderItemDto mapItemToDto(OrderItem item) {
        OrderItemDto dto = new OrderItemDto();
        dto.setId(item.getId());
        dto.setProductId(item.getProductId());
        dto.setProductName(item.getProductName());
        dto.setQuantity(item.getQuantity());
        dto.setPrice(item.getPrice());
        dto.setSubtotal(item.getSubtotal());
        return dto;
    }
}
