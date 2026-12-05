package com.example.orderprocessing.mapper;
import java.math.BigDecimal;
import java.util.List;
import org.springframework.stereotype.Component;

/** Renders the DISPLAY output of the source program, one LF after each line. */
@Component
public class OrderReportFormatter {
    private static final String SEPARATOR = "-".repeat(50);

    public String format(List<OrderResult> orders, Summary summary) {
        var report = new StringBuilder();
        line(report, SEPARATOR);
        line(report, "CUSTOMER ORDER PROCESSING REPORT");
        line(report, "Sample rules: 10% discount from 500, tax 8%");
        line(report, SEPARATOR);
        for (OrderResult order : orders) {
            switch (order.outcome()) {
                case CANCELLED -> line(report, "Order " + orderId(order) + " cancelled");
                case REJECTED -> line(report,
                        "Order " + orderId(order) + " rejected: " + order.rejectionReason());
                case PROCESSED -> appendProcessedOrder(report, order);
            }
            line(report, SEPARATOR);
        }
        line(report, "ORDER SUMMARY");
        line(report, "Processed: " + count(summary.processed()));
        line(report, "Cancelled: " + count(summary.cancelled()));
        line(report, "Rejected:  " + count(summary.rejected()));
        line(report, "Subtotal:  " + amount(summary.totalSubtotal()));
        line(report, "Discount:  " + amount(summary.totalDiscount()));
        line(report, "Tax:       " + amount(summary.totalTax()));
        line(report, "Total sales: " + amount(summary.totalSales()));
        line(report, SEPARATOR);
        return report.toString();
    }

    private static void appendProcessedOrder(StringBuilder report, OrderResult order) {
        line(report, "Order:    " + orderId(order));
        line(report, "Customer: " + order.customerName());
        line(report, "Product:  " + order.productName());
        line(report, "Quantity: " + count(order.quantity()));
        line(report, "Unit price: " + amount(order.unitPrice()));
        line(report, "Subtotal:   " + amount(order.subtotal()));
        line(report, "Discount:   " + amount(order.discountAmount()));
        line(report, "Tax:        " + amount(order.taxAmount()));
        // The source literal has no space after the colon.
        line(report, "Order total:" + amount(order.orderTotal()));
    }
}
