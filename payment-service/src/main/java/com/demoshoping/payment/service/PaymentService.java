package com.demoshoping.payment.service;

import com.demoshoping.payment.dto.PaymentRequest;
import com.demoshoping.payment.model.Payment;
import com.demoshoping.payment.repository.PaymentRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PaymentService {
    private final PaymentRepository paymentRepository;

    public Payment processPayment(PaymentRequest request) {
        Payment payment = new Payment();
        payment.setOrderId(request.getOrderId());
        payment.setAmount(request.getAmount());
        payment.setPaymentMethod(request.getPaymentMethod());
        payment.setCardNumber(request.getCardNumber());
        payment.setCardHolderName(request.getCardHolderName());
        
        // Mock payment processing logic
        // In a real app, integrate with Stripe/PayPal here
        boolean success = true; 

        if (success) {
            payment.setStatus("COMPLETED");
            payment.setTransactionId("TXN-" + UUID.randomUUID().toString());
        } else {
            payment.setStatus("FAILED");
        }

        return paymentRepository.save(payment);
    }

    public Payment getPaymentByOrderId(Long orderId) {
        return paymentRepository.findByOrderId(orderId)
                .orElseThrow(() -> new RuntimeException("Payment not found"));
    }
}
