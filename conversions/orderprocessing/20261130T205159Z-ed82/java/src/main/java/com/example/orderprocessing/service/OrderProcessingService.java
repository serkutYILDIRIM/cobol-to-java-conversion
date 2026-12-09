package com.example.orderprocessing.service;

import org.springframework.stereotype.Service;
import java.math.BigDecimal;
import java.util.List;
@Service
public class OrderProcessingService {
    private static final BigDecimal DISCOUNT_THRESHOLD = new BigDecimal("500");
    private static final BigDecimal DISCOUNT_RATE = new BigDecimal("0.10");
    private static final BigDecimal TAX_RATE = new BigDecimal("0.08");
    private static final BigDecimal ZERO = new BigDecimal("0.00");

    private final OrderReportFormatter formatter;

    public OrderProcessingService(OrderReportFormatter formatter) {
        this.formatter = formatter;
    }

    public OrderProcessingRunResponse run() {
        return process(EmbeddedOrders.orders());
    }
}
