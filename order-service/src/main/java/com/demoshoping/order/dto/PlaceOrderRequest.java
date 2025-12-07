package com.demoshoping.order.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class PlaceOrderRequest {
    @NotNull
    private ShippingAddressDto shippingAddress;

    @NotBlank
    private String paymentMethod;
}
