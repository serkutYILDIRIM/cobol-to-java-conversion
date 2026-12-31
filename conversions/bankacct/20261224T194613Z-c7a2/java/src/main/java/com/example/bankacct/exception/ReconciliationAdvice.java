package com.example.bankacct.exception;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ProblemDetail;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class ReconciliationAdvice {
    private static final Logger LOGGER = LoggerFactory.getLogger(ReconciliationAdvice.class);

    @ExceptionHandler(ReconciliationException.class)
    public ResponseEntity<ProblemDetail> handleImbalance(ReconciliationException exception) {
        LOGGER.error("BANKACCT reconciliation failed: {}", exception.getMessage());
        var problem = ProblemDetail.forStatusAndDetail(HttpStatus.INTERNAL_SERVER_ERROR, exception.getMessage());
        problem.setTitle("Reconciliation failed");
        problem.setProperty("report", exception.report());
        return ResponseEntity.internalServerError().contentType(MediaType.APPLICATION_PROBLEM_JSON).body(problem);
    }
}
