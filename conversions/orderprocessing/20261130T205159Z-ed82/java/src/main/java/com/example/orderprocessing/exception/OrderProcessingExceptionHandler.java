package com.example.orderprocessing.exception;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class OrderProcessingExceptionHandler {
    private static final Logger LOG = LoggerFactory.getLogger(OrderProcessingExceptionHandler.class);

    @ExceptionHandler({IllegalStateException.class, IllegalArgumentException.class,
            ArithmeticException.class})
    }
}
