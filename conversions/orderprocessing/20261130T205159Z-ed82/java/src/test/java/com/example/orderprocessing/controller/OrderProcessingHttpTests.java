package com.example.orderprocessing.controller;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class OrderProcessingHttpTests {
    @LocalServerPort
    private int port;
}
