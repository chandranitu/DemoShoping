package com.demoshoping.checkout.dto;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class CheckoutResponse {
    private String orderNumber;
    private String status;
    private String message;
}
