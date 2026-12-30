package com.example.bankacct.controller;

import org.springframework.web.bind.annotation.RestController;

@RestController
public class BankAccountController {
    private final BankAccountService service;
    private final BankReportFormatter formatter;
}
