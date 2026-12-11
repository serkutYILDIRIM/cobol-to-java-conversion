package com.example.orderprocessing.service;

import com.example.orderprocessing.dto.OrderProcessingRunResponse;
import com.example.orderprocessing.dto.OrderProcessingRunResponse.OrderResult;
import com.example.orderprocessing.dto.OrderProcessingRunResponse.Outcome;
import com.example.orderprocessing.dto.OrderProcessingRunResponse.Summary;
import com.example.orderprocessing.mapper.OrderReportFormatter;
import com.example.orderprocessing.model.CustomerOrder;
import com.example.orderprocessing.model.EmbeddedOrders;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;
import org.springframework.stereotype.Service;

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

    OrderProcessingRunResponse process(List<CustomerOrder> orders) {
        // The source table holds five entries; within that bound no counter or
        // total can overflow, so no truncation behavior has to be defined.
        if (orders.size() > EmbeddedOrders.ORDER_COUNT) {
            throw new IllegalArgumentException("The order table holds at most "
                    + EmbeddedOrders.ORDER_COUNT + " orders");
        }
        var results = new ArrayList<OrderResult>();
        int processed = 0;
        int cancelled = 0;
        int rejected = 0;
        BigDecimal totalSubtotal = ZERO;
        BigDecimal totalDiscount = ZERO;
        BigDecimal totalTax = ZERO;
        BigDecimal totalSales = ZERO;

        for (CustomerOrder order : orders) {
            if (order.isCancelled()) {
                cancelled++;
                results.add(unprocessed(order, Outcome.CANCELLED, null));
                continue;
            }
            String rejectionReason = rejectionReason(order);
            if (rejectionReason != null) {
                rejected++;
                results.add(unprocessed(order, Outcome.REJECTED, rejectionReason));
                continue;
            }
            BigDecimal subtotal = order.unitPrice().multiply(BigDecimal.valueOf(order.quantity()));
            BigDecimal discount = subtotal.compareTo(DISCOUNT_THRESHOLD) >= 0
                    ? rounded(subtotal.multiply(DISCOUNT_RATE)) : ZERO;
            BigDecimal taxable = subtotal.subtract(discount);
            BigDecimal tax = rounded(taxable.multiply(TAX_RATE));
            BigDecimal orderTotal = taxable.add(tax);

            processed++;
            totalSubtotal = totalSubtotal.add(subtotal);
            totalDiscount = totalDiscount.add(discount);
            totalTax = totalTax.add(tax);
            totalSales = totalSales.add(orderTotal);
            results.add(new OrderResult(order.orderId(), order.displayCustomerName(),
                    order.displayProductName(), order.quantity(), order.unitPrice(),
                    Outcome.PROCESSED, null, subtotal, discount, tax, orderTotal));
        }

        var summary = new Summary(processed, cancelled, rejected,
                totalSubtotal, totalDiscount, totalTax, totalSales);
        return new OrderProcessingRunResponse(results, summary, formatter.format(results, summary));
    }

    // Order of checks follows the source EVALUATE, after the cancelled branch.
    private static String rejectionReason(CustomerOrder order) {
        if (!order.isActive()) {
            return "invalid status";
        }
        if (order.quantity() == 0) {
            return "quantity must be positive";
        }
        if (order.unitPrice().signum() == 0) {
            return "price must be positive";
        }
        return null;
    }

    private static OrderResult unprocessed(CustomerOrder order, Outcome outcome, String reason) {
        return new OrderResult(order.orderId(), order.displayCustomerName(),
                order.displayProductName(), order.quantity(), order.unitPrice(),
                outcome, reason, null, null, null, null);
    }

    // COBOL ROUNDED default: nearest, ties away from zero.
    private static BigDecimal rounded(BigDecimal value) {
        return value.setScale(2, RoundingMode.HALF_UP);
    }
}
