package com.example.orderprocessing.exception;

import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class OrderProcessingExceptionHandler {
    private static final Logger LOG = LoggerFactory.getLogger(OrderProcessingExceptionHandler.class);
}
