package com.example.bankacct.exception;

import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class ReconciliationAdvice {
    private static final Logger LOGGER = LoggerFactory.getLogger(ReconciliationAdvice.class);

    public ResponseEntity<ProblemDetail> handleImbalance(ReconciliationException exception) {
    }
}
