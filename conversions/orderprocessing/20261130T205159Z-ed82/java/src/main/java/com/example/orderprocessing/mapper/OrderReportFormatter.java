package com.example.orderprocessing.mapper;
import org.springframework.stereotype.Component;


@Component
public class OrderReportFormatter {
    private static final String SEPARATOR = "-".repeat(50);

    public String format(List<OrderResult> orders, Summary summary) {
        var report = new StringBuilder();
        line(report, SEPARATOR);

        return report.toString();
    }
}
