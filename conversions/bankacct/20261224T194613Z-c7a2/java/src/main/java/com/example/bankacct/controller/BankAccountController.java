package com.example.bankacct.controller;

import com.example.bankacct.mapper.BankReportFormatter;
import com.example.bankacct.service.BankAccountService;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class BankAccountController {
    private final BankAccountService service;
    private final BankReportFormatter formatter;

    public BankAccountController(BankAccountService service, BankReportFormatter formatter) {
        this.service = service;
        this.formatter = formatter;
    }
}
