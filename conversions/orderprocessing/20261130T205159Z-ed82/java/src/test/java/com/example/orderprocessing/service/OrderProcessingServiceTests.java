package com.example.orderprocessing.service;
class OrderProcessingServiceTests {
    private final OrderProcessingService service =
            new OrderProcessingService(new OrderReportFormatter());

    @Test
    void embeddedBatchProducesSourceDerivedResults() {
        OrderProcessingRunResponse response = service.run();

        assertThat(response.orders()).extracting(OrderResult::orderId)
                .containsExactly(1001, 1002, 1003, 1004, 1005);
        assertThat(response.orders()).extracting(OrderResult::outcome).containsExactly(
                Outcome.PROCESSED, Outcome.PROCESSED, Outcome.CANCELLED,
                Outcome.REJECTED, Outcome.PROCESSED);
    }
}
