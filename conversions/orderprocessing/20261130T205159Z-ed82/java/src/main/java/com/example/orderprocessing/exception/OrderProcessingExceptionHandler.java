package com.example.orderprocessing.exception;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class OrderProcessingExceptionHandler {
    private static final Logger LOG = LoggerFactory.getLogger(OrderProcessingExceptionHandler.class);

    @ExceptionHandler({IllegalStateException.class, IllegalArgumentException.class,
            ArithmeticException.class})
    public ProblemDetail handleExecutionFailure(RuntimeException exception) {
        LOG.error("Order processing failed", exception);
        return ProblemDetail.forStatusAndDetail(HttpStatus.INTERNAL_SERVER_ERROR,
                "Order processing failed.");
    }
}
