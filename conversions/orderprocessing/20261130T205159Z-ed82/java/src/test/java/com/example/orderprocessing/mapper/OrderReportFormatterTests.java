package com.example.orderprocessing.mapper;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.orderprocessing.dto.OrderProcessingRunResponse.OrderResult;
import com.example.orderprocessing.dto.OrderProcessingRunResponse.Outcome;
import com.example.orderprocessing.dto.OrderProcessingRunResponse.Summary;
import com.example.orderprocessing.service.OrderProcessingService;
import java.math.BigDecimal;
import java.util.List;
import org.junit.jupiter.api.Test;

class OrderReportFormatterTests {
    private static final String SEPARATOR = "-".repeat(50);
    private final OrderReportFormatter formatter = new OrderReportFormatter();

    @Test
    void embeddedBatchReportMatchesTheSourceDisplayStatements() {
        String expected = String.join("\n",
                SEPARATOR,
                "CUSTOMER ORDER PROCESSING REPORT",
                "Sample rules: 10% discount from 500, tax 8%",
                SEPARATOR,
                "Order:    1001",
                "Customer: Sample Customer A",
                "Product:  Office Chair",
                "Quantity: 003",
                "Unit price: 125.00",
                "Subtotal:   375.00",
                "Discount:   0.00",
                "Tax:        30.00",
                "Order total:405.00",
                SEPARATOR,
                "Order:    1002",
                "Customer: Sample Customer B",
                "Product:  Desk Lamp",
                "Quantity: 012",
                "Unit price: 45.00",
                "Subtotal:   540.00",
                "Discount:   54.00",
                "Tax:        38.88",
                "Order total:524.88",
                SEPARATOR,
                "Order 1003 cancelled",
                SEPARATOR,
                "Order 1004 rejected: quantity must be positive",
                SEPARATOR,
                "Order:    1005",
                "Customer: Sample Customer E",
                "Product:  Monitor Stand",
                "Quantity: 004",
                "Unit price: 75.00",
                "Subtotal:   300.00",
                "Discount:   0.00",
                "Tax:        24.00",
                "Order total:324.00",
                SEPARATOR,
                "ORDER SUMMARY",
                "Processed: 003",
                "Cancelled: 001",
                "Rejected:  001",
                "Subtotal:  1215.00",
                "Discount:  54.00",
                "Tax:       92.88",
                "Total sales: 1253.88",
                SEPARATOR,
                "");

        assertThat(new OrderProcessingService(formatter).run().report()).isEqualTo(expected);
    }

    @Test
    void numericFieldsKeepLeadingZerosAndAmountsAreUngrouped() {
        var order = new OrderResult(7, "A", "B", 999, new BigDecimal("0.50"), Outcome.PROCESSED,
                null, new BigDecimal("499.50"), new BigDecimal("0.00"),
                new BigDecimal("39.96"), new BigDecimal("539.46"));
        var summary = new Summary(1, 0, 0, new BigDecimal("9999999999.99"),
                new BigDecimal("0.00"), new BigDecimal("0.05"), new BigDecimal("1234567.80"));

        assertThat(formatter.format(List.of(order), summary)).contains(
                "Order:    0007\n", "Quantity: 999\n", "Unit price: 0.50\n",
                "Discount:   0.00\n", "Subtotal:  9999999999.99\n", "Tax:       0.05\n",
                "Total sales: 1234567.80\n");
    }
}
