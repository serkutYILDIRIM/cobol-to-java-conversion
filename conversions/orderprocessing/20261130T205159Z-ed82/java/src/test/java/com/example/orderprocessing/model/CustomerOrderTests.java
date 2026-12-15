package com.example.orderprocessing.model;


class CustomerOrderTests {
    @Test
    void namesKeepFixedWidthsAndTrimRemovesOnlySpaces() {
        var order = new CustomerOrder(1, "  Ada\tLovelace\t", "Desk", 1, new BigDecimal("8.5"), 'A');

        assertThat(order.customerName()).hasSize(25).startsWith("  Ada\tLovelace\t ");
        assertThat(order.productName()).isEqualTo("Desk" + " ".repeat(16));
        assertThat(order.displayCustomerName()).isEqualTo("Ada\tLovelace\t");
        assertThat(order.displayProductName()).isEqualTo("Desk");
        assertThat(order.unitPrice()).isEqualTo(new BigDecimal("8.50"));
    }

    @Test
    void valuesOutsideTheSourcePicturesAreRefused() {
        BigDecimal price = new BigDecimal("1.00");
        assertThatIllegalArgumentException().isThrownBy(
                () -> new CustomerOrder(10000, "", "", 1, price, 'A'));
        assertThatIllegalArgumentException().isThrownBy(
                () -> new CustomerOrder(1, "", "", 1000, price, 'A'));
        assertThatIllegalArgumentException().isThrownBy(
                () -> new CustomerOrder(1, "", "", 1, new BigDecimal("100000.00"), 'A'));
        assertThatIllegalArgumentException().isThrownBy(
                () -> new CustomerOrder(1, "", "", 1, new BigDecimal("1.005"), 'A'));
        assertThatIllegalArgumentException().isThrownBy(
                () -> new CustomerOrder(1, "x".repeat(26), "", 1, price, 'A'));
    }

    @Test
    void embeddedOrdersMatchTheSourceLiterals() {
        assertThat(EmbeddedOrders.orders()).hasSize(EmbeddedOrders.ORDER_COUNT);
        CustomerOrder fourth = EmbeddedOrders.orders().get(3);

    }
}
