package com.example.bankacct.mapper;

import org.springframework.stereotype.Component;

@Component
public class BankReportFormatter {
    private static final String SEPARATOR = "-".repeat(72);
    private static final String DOUBLE_LINE = "=".repeat(72);

    public String format(Result result) {
        var report = new StringBuilder();
        try (var out = new Formatter(report, Locale.ROOT)) {
        }
        return report.toString();
    }
}
