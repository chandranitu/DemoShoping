package com.demoshoping.checkout.controller;

import com.demoshoping.checkout.dto.CheckoutRequest;
import com.demoshoping.checkout.dto.CheckoutResponse;
import com.demoshoping.checkout.service.CheckoutService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/checkout")
@RequiredArgsConstructor
public class CheckoutController {
    private final CheckoutService checkoutService;

    @PostMapping
    public ResponseEntity<CheckoutResponse> checkout(
            @RequestHeader("X-User-Id") Long userId,
            @RequestBody CheckoutRequest request) {
        return ResponseEntity.ok(checkoutService.placeOrder(userId, request));
    }
}
