package com.example.orderprocessing.controller;

import com.example.orderprocessing.dto.OrderProcessingRunResponse;
import com.example.orderprocessing.service.OrderProcessingService;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/orders")
public class OrderProcessingController {
    private final OrderProcessingService service;

    public OrderProcessingController(OrderProcessingService service) {
        this.service = service;
    }

    @PostMapping("/runs")
    public OrderProcessingRunResponse run() {
        return service.run();
    }
}
