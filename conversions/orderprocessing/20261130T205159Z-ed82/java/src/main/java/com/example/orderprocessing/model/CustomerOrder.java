package com.example.orderprocessing.model;

public record CustomerOrder(int orderId, String customerName, String productName,
                            int quantity, BigDecimal unitPrice, char status) {
    public static final int CUSTOMER_NAME_WIDTH = 25;
    public static final int PRODUCT_NAME_WIDTH = 20;
    public static final char ACTIVE = 'A';
    public static final char CANCELLED = 'C';
    private static final BigDecimal MAX_UNIT_PRICE = new BigDecimal("99999.99");

    public CustomerOrder {
        if (orderId < 0 || orderId > 9999) {
            throw new IllegalArgumentException("Order ID must fit PIC 9(4)");
        }
        if (quantity < 0 || quantity > 999) {
            throw new IllegalArgumentException("Quantity must fit PIC 9(3)");
        }
        if (unitPrice.signum() < 0 || unitPrice.scale() > 2
                || unitPrice.compareTo(MAX_UNIT_PRICE) > 0) {
            throw new IllegalArgumentException("Unit price must fit PIC 9(5)V99");
        }
        unitPrice = unitPrice.setScale(2);
        customerName = pad(customerName, CUSTOMER_NAME_WIDTH);
        productName = pad(productName, PRODUCT_NAME_WIDTH);
    }

    public boolean isActive() {
        return status == ACTIVE;
    }
}
