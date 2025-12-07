package com.demoshoping.shopping.controller;

import com.demoshoping.shopping.dto.AddToCartRequest;
import com.demoshoping.shopping.dto.CartItemDto;
import com.demoshoping.shopping.service.CartService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/shopping/cart")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class CartController {

    private final CartService cartService;

    @GetMapping
    public ResponseEntity<?> getCart(@RequestHeader("X-User-Id") Long userId) {
        List<CartItemDto> items = cartService.getCartItems(userId);
        
        BigDecimal totalAmount = items.stream()
                .map(CartItemDto::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        
        int totalItems = items.stream()
                .mapToInt(CartItemDto::getQuantity)
                .sum();

        return ResponseEntity.ok(Map.of(
                "success", true,
                "data", Map.of(
                        "items", items,
                        "totalItems", totalItems,
                        "totalAmount", totalAmount
                )
        ));
    }

    @PostMapping
    public ResponseEntity<?> addToCart(
            @RequestHeader("X-User-Id") Long userId,
            @Valid @RequestBody AddToCartRequest request) {
        try {
            CartItemDto cartItem = cartService.addToCart(userId, request);
            return ResponseEntity.status(HttpStatus.CREATED).body(Map.of(
                    "success", true,
                    "data", cartItem,
                    "message", "Product added to cart"
            ));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "error", e.getMessage()
            ));
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<?> removeFromCart(
            @RequestHeader("X-User-Id") Long userId,
            @PathVariable Long id) {
        try {
            cartService.removeFromCart(userId, id);
            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Item removed from cart"
            ));
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(Map.of(
                    "success", false,
                    "error", e.getMessage()
            ));
        }
    }

    @DeleteMapping
    public ResponseEntity<?> clearCart(@RequestHeader("X-User-Id") Long userId) {
        cartService.clearCart(userId);
        return ResponseEntity.ok(Map.of(
                "success", true,
                "message", "Cart cleared"
        ));
    }
}
