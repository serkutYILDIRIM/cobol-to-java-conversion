package com.example.bankacct.mapper;

import com.example.bankacct.model.BankBatch.Result;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.Formatter;
import java.util.Locale;

@Component
public class BankReportFormatter {
    private static final String SEPARATOR = "-".repeat(72);
    private static final String DOUBLE_LINE = "=".repeat(72);

    public String format(Result result) {
        var report = new StringBuilder();
        try (var out = new Formatter(report, Locale.ROOT)) {
            out.format("%s\nDAILY BANK ACCOUNT TRANSACTION REPORT\n%s\n", DOUBLE_LINE, DOUBLE_LINE);
            out.format("%-4s%-12s%-8s%-8s%-14s%-26s\n%s\n",
                    "NO", "TYPE", "FROM", "TO", "      AMOUNT", "RESULT", SEPARATOR);

            int number = 0;
            for (var row : result.transactions()) {
                var transaction = row.transaction();
                out.format("%2d  %-10s  %6s  %6s  %,12.2f  %-30s\n",
                        ++number, transaction.type(), suppressedId(transaction.from()),
                        suppressedId(transaction.to()), transaction.amount(), row.reason());
            }
            out.format("%s\n \nACCOUNTS RANKED BY CLOSING BALANCE\n%s\n", SEPARATOR, SEPARATOR);
            out.format("%-6s%-8s%-22s%-10s%-8s%-5s%-13s\n%s\n",
                    "RANK", "NUMBER", "HOLDER", "TYPE", "STATUS", "TXNS", "      BALANCE", SEPARATOR);

            int rank = 0;
            for (var row : result.accounts()) {
                var account = row.account();
                out.format("%2d    %06d  %-20s  %-8s  %-6s  %3d  %,13.2f\n",
                        ++rank, account.number(), account.holder(), account.type(), account.status(),
                        row.transactionCount(), row.balance());
            }

            var totals = result.totals();
            out.format("%s\n \nCONTROL TOTALS\n%s\n", SEPARATOR, SEPARATOR);
            out.format("TRANSACTIONS POSTED   : %03d\n", totals.posted());
            out.format("TRANSACTIONS REJECTED : %03d\n", totals.rejected());
            total(out, "OPENING BALANCE TOTAL", totals.opening());
            total(out, "DEPOSITS", totals.deposits());
            total(out, "WITHDRAWALS", totals.withdrawals());
            total(out, "TRANSFERS (INTERNAL)", totals.transfers());
            total(out, "INTEREST PAID", totals.interest());
            total(out, "FEES CHARGED", totals.fees());
            total(out, "CLOSING BALANCE TOTAL", totals.closing());
            out.format("%s\nRECONCILIATION: %s\n%s\n", SEPARATOR,
                    totals.balanced() ? "BALANCED" : "OUT OF BALANCE", DOUBLE_LINE);
        }
        return report.toString();
    }
}
