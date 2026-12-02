package com.example.orderprocessing.dto;

public record OrderProcessingRunResponse(List<OrderResult> orders, Summary summary, String report) {
}
