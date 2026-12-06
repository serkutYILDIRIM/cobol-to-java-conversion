package com.example.orderprocessing.model;

public record CustomerOrder(int orderId, String customerName, String productName,
                            int quantity, BigDecimal unitPrice, char status) {
}
