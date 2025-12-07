package com.demoshoping.checkout.dto;

import lombok.Data;

@Data
public class CheckoutRequest {
    private ShippingAddressDto shippingAddress;
    private String paymentMethod;
    private String cardNumber;
    private String cardHolderName;
    private String cvv;
    private String expiryDate;
}
