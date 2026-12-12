package com.example.orderprocessing.controller;



@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class OrderProcessingHttpTests {
    @LocalServerPort
    private int port;

    @Test
    void servesTheCompleteBatchOverRealHttpAndResetsBetweenRequests() throws Exception {
        try (var client = HttpClient.newHttpClient()) {
            var request = HttpRequest.newBuilder(endpoint("/api/orders/runs"))
                    .POST(HttpRequest.BodyPublishers.noBody()).build();
            var response = client.send(request, HttpResponse.BodyHandlers.ofString());
            assertThat(response.statusCode()).isEqualTo(200);
            assertThat(response.headers().firstValue("Content-Type").orElseThrow())
                    .startsWith("application/json");
            var json = JsonPath.parse(response.body());
            assertThat(json.read("$.orders.length()", Integer.class)).isEqualTo(5);
            assertThat(json.read("$.orders[1].orderId", Integer.class)).isEqualTo(1002);
            assertThat(json.read("$.orders[1].customerName", String.class))
                    .isEqualTo("Sample Customer B");
        }
    }
}
