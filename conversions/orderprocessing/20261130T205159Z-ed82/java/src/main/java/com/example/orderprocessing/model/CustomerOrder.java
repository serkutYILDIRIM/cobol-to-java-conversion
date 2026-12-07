package com.example.orderprocessing.model;

import java.math.BigDecimal;

/**
 * One customer-order table entry. Names keep their fixed COBOL widths; the
 * status is the raw one-character field, so unknown values remain representable.
 */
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

    public boolean isCancelled() {
        return status == CANCELLED;
    }

    public String displayCustomerName() {
        return trimSpaces(customerName);
    }

    public String displayProductName() {
        return trimSpaces(productName);
    }

    private static String pad(String value, int width) {
        if (value.length() > width) {
            throw new IllegalArgumentException("Text exceeds its PIC X(" + width + ") field");
        }
        return value + " ".repeat(width - value.length());
    }

    // FUNCTION TRIM removes spaces only, unlike String.strip().
    private static String trimSpaces(String value) {
        int start = 0;
        int end = value.length();
        while (start < end && value.charAt(start) == ' ') {
            start++;
        }
        while (end > start && value.charAt(end - 1) == ' ') {
            end--;
        }
        return value.substring(start, end);
    }
}
