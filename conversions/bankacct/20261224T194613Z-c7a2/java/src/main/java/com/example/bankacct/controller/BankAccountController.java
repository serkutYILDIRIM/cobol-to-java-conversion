package com.example.bankacct.controller;

import com.example.bankacct.exception.ReconciliationException;
import com.example.bankacct.mapper.BankReportFormatter;
import com.example.bankacct.service.BankAccountService;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class BankAccountController {
    private final BankAccountService service;
    private final BankReportFormatter formatter;

    public BankAccountController(BankAccountService service, BankReportFormatter formatter) {
        this.service = service;
        this.formatter = formatter;
    }

    @GetMapping(value = "/api/bank-accounts/report", produces = MediaType.TEXT_PLAIN_VALUE + ";charset=UTF-8")
    public String report() {
        var result = service.runSampleBatch();
        String report = formatter.format(result);
        if (!result.totals().balanced()) {
            throw new ReconciliationException(report);
        }
        return report;
    }
}
