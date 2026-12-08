package com.example.orderprocessing.model;

import java.math.BigDecimal;
import java.util.List;

/** The sample orders loaded by the source paragraph prepare-sample-data. */
public final class EmbeddedOrders {
    public static final int ORDER_COUNT = 5;

    private static final List<CustomerOrder> ORDERS = List.of(
            order(1001, "Sample Customer A", "Office Chair", 3, "125.00", CustomerOrder.ACTIVE),
            order(1002, "Sample Customer B", "Desk Lamp", 12, "45.00", CustomerOrder.ACTIVE),
            order(1003, "Sample Customer C", "Bookshelf", 2, "180.00", CustomerOrder.CANCELLED),
            order(1004, "Sample Customer D", "Notebook", 0, "8.50", CustomerOrder.ACTIVE),
            order(1005, "Sample Customer E", "Monitor Stand", 4, "75.00", CustomerOrder.ACTIVE));

    private EmbeddedOrders() {
    }

    public static List<CustomerOrder> orders() {
        return ORDERS;
    }

    private static CustomerOrder order(int id, String customer, String product,
                                       int quantity, String unitPrice, char status) {
        return new CustomerOrder(id, customer, product, quantity, new BigDecimal(unitPrice), status);
    }
}
