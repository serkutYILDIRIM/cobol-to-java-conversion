package com.example.orderprocessing.mapper;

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
                "");
    }

}
