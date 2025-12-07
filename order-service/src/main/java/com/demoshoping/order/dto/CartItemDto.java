package com.demoshoping.order.dto;

import lombok.Data;

@Data
public class CartItemDto {
    private Long id;
    private ProductDto product;
    private Integer quantity;
}
