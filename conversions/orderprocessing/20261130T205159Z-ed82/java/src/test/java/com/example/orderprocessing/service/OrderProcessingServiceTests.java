package com.example.orderprocessing.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalArgumentException;

import com.example.orderprocessing.dto.OrderProcessingRunResponse;
import com.example.orderprocessing.dto.OrderProcessingRunResponse.OrderResult;
import com.example.orderprocessing.dto.OrderProcessingRunResponse.Outcome;
import com.example.orderprocessing.dto.OrderProcessingRunResponse.Summary;
import com.example.orderprocessing.mapper.OrderReportFormatter;
import com.example.orderprocessing.model.CustomerOrder;
import java.math.BigDecimal;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import org.junit.jupiter.api.Test;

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
        assertAmounts(response.orders().get(0), "375.00", "0.00", "30.00", "405.00");
        assertAmounts(response.orders().get(1), "540.00", "54.00", "38.88", "524.88");
        assertAmounts(response.orders().get(4), "300.00", "0.00", "24.00", "324.00");
        assertThat(response.orders().get(0).customerName()).isEqualTo("Sample Customer A");
        assertThat(response.orders().get(0).productName()).isEqualTo("Office Chair");

        OrderResult cancelled = response.orders().get(2);
        assertThat(cancelled.rejectionReason()).isNull();
        assertThat(cancelled.subtotal()).isNull();
        assertThat(cancelled.orderTotal()).isNull();
        OrderResult rejected = response.orders().get(3);
        assertThat(rejected.rejectionReason()).isEqualTo("quantity must be positive");
        assertThat(rejected.subtotal()).isNull();

        assertThat(response.summary()).isEqualTo(new Summary(3, 1, 1,
                new BigDecimal("1215.00"), new BigDecimal("54.00"),
                new BigDecimal("92.88"), new BigDecimal("1253.88")));
    }

    @Test
    void discountStartsExactlyAtTheThreshold() {
        assertAmounts(single(1, "499.99"), "499.99", "0.00", "40.00", "539.99");
        assertAmounts(single(1, "500.00"), "500.00", "50.00", "36.00", "486.00");
        assertAmounts(single(2, "250.00"), "500.00", "50.00", "36.00", "486.00");
    }

    @Test
    void discountAndTaxRoundHalfUpToCents() {
        // 500.05 * 0.10 = 50.005 -> 50.01; 450.04 * 0.08 = 36.0032 -> 36.00
        assertAmounts(single(1, "500.05"), "500.05", "50.01", "36.00", "486.04");
        // 0.07 * 0.08 = 0.0056 -> 0.01; 0.06 * 0.08 = 0.0048 -> 0.00
        assertAmounts(single(1, "0.07"), "0.07", "0.00", "0.01", "0.08");
        assertAmounts(single(1, "0.06"), "0.06", "0.00", "0.00", "0.06");
    }

    @Test
    void largestFieldValuesStayWithinTheSourcePictures() {
        assertAmounts(single(999, "99999.99"),
                "99899990.01", "9989999.00", "7192799.28", "97102790.29");
    }

    @Test
    void classificationFollowsTheSourcePrecedence() {
        OrderProcessingRunResponse response = service.process(List.of(
                order(1, 0, "0.00", 'C'),
                order(2, 0, "0.00", 'X'),
                order(3, 0, "0.00", ' '),
                order(4, 0, "0.00", 'A'),
                order(5, 7, "0.00", 'A')));

        assertThat(response.orders()).extracting(OrderResult::outcome).containsExactly(
                Outcome.CANCELLED, Outcome.REJECTED, Outcome.REJECTED,
                Outcome.REJECTED, Outcome.REJECTED);
        assertThat(response.orders()).extracting(OrderResult::rejectionReason).containsExactly(
                null, "invalid status", "invalid status",
                "quantity must be positive", "price must be positive");
        BigDecimal zero = new BigDecimal("0.00");
        assertThat(response.summary()).isEqualTo(new Summary(0, 1, 4, zero, zero, zero, zero));
        assertThat(response.report()).contains(
                "Order 0002 rejected: invalid status\n",
                "Order 0005 rejected: price must be positive\n");
    }

    @Test
    void moreOrdersThanTheSourceTableHoldsAreRefused() {
        assertThatIllegalArgumentException().isThrownBy(
                () -> service.process(Collections.nCopies(6, order(1, 1, "1.00", 'A'))));
    }

    @Test
    void repeatedAndConcurrentRunsDoNotShareWorkingState() throws Exception {
        OrderProcessingRunResponse expected = service.run();
        assertThat(service.run()).isEqualTo(expected);

        try (var executor = Executors.newFixedThreadPool(8)) {
            Callable<OrderProcessingRunResponse> task = service::run;
            for (Future<OrderProcessingRunResponse> result
                    : executor.invokeAll(Collections.nCopies(200, task))) {
                assertThat(result.get()).isEqualTo(expected);
            }
        }
    }

    private OrderResult single(int quantity, String unitPrice) {
        OrderProcessingRunResponse response =
                service.process(List.of(order(1, quantity, unitPrice, 'A')));
        assertThat(response.summary().processed()).isEqualTo(1);
        OrderResult result = response.orders().getFirst();
        assertThat(response.summary().totalSales()).isEqualTo(result.orderTotal());
        return result;
    }

    private static CustomerOrder order(int id, int quantity, String unitPrice, char status) {
        return new CustomerOrder(id, "Customer", "Product", quantity,
                new BigDecimal(unitPrice), status);
    }

    private static void assertAmounts(OrderResult result, String subtotal, String discount,
                                      String tax, String total) {
        assertThat(result.outcome()).isEqualTo(Outcome.PROCESSED);
        assertThat(result.subtotal()).isEqualTo(new BigDecimal(subtotal));
        assertThat(result.discountAmount()).isEqualTo(new BigDecimal(discount));
        assertThat(result.taxAmount()).isEqualTo(new BigDecimal(tax));
        assertThat(result.orderTotal()).isEqualTo(new BigDecimal(total));
    }
}
