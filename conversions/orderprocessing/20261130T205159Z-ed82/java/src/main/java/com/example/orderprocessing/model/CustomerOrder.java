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
}
