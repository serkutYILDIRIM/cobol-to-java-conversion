package com.example.bankacct.exception;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ProblemDetail;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class ReconciliationAdvice {
    private static final Logger LOGGER = LoggerFactory.getLogger(ReconciliationAdvice.class);

    @ExceptionHandler(ReconciliationException.class)
    public ResponseEntity<ProblemDetail> handleImbalance(ReconciliationException exception) {

    }
}
