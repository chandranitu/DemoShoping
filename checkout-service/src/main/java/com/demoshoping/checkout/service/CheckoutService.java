package com.demoshoping.checkout.service;

import com.demoshoping.checkout.dto.CheckoutRequest;
import com.demoshoping.checkout.dto.CheckoutResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class CheckoutService {
    private final WebClient.Builder webClientBuilder;

    public CheckoutResponse placeOrder(Long userId, CheckoutRequest request) {
        try {
            // 1. Create Order (Order Service)
            Map orderResponse = webClientBuilder.build()
                    .post()
                    .uri("http://order-service/api/orders")
                    .header("X-User-Id", userId.toString())
                    .bodyValue(request)
                    .retrieve()
                    .bodyToMono(Map.class)
                    .block();

            if (orderResponse == null || !(Boolean) orderResponse.get("success")) {
                throw new RuntimeException("Order placement failed");
            }

            Map<String, Object> orderData = (Map<String, Object>) orderResponse.get("data");
            Integer orderId = (Integer) orderData.get("id"); // JSON numbers might be Integer or Double
            Double amount = (Double) orderData.get("totalAmount"); // JSON numbers are Double usually

            // 2. Process Payment (Payment Service)
            Map<String, Object> paymentRequest = Map.of(
                    "orderId", orderId,
                    "amount", amount,
                    "paymentMethod", request.getPaymentMethod(),
                    "cardNumber", request.getCardNumber() != null ? request.getCardNumber() : "",
                    "cardHolderName", request.getCardHolderName() != null ? request.getCardHolderName() : ""
            );

            try {
                webClientBuilder.build()
                        .post()
                        .uri("http://payment-service/api/payments")
                        .bodyValue(paymentRequest)
                        .retrieve()
                        .bodyToMono(Map.class)
                        .block();
            } catch (Exception e) {
                // If payment fails, we should ideally cancel the order.
                // For now, we just log and throw, leaving order as PENDING (or whatever OrderService set)
                System.err.println("Payment failed: " + e.getMessage());
                // In a real system: Call Order Service to set status to FAILED
                throw new RuntimeException("Payment processing failed: " + e.getMessage());
            }

            // 3. Return Success
            return CheckoutResponse.builder()
                    .orderNumber((String) orderData.get("orderNumber"))
                    .status("SUCCESS")
                    .message("Order placed and paid successfully")
                    .build();

        } catch (Exception e) {
            throw new RuntimeException("Checkout failed: " + e.getMessage());
        }
    }
}
