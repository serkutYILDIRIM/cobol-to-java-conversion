package com.example.orderprocessing.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.example.orderprocessing.exception.OrderProcessingExceptionHandler;
import com.example.orderprocessing.service.OrderProcessingService;
import com.jayway.jsonpath.JsonPath;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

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
            assertThat(json.read("$.orders[1].outcome", String.class)).isEqualTo("PROCESSED");
            assertThat(json.read("$.orders[1].discountAmount", Double.class)).isEqualTo(54.00);
            assertThat(json.read("$.orders[1].orderTotal", Double.class)).isEqualTo(524.88);
            assertThat(json.read("$.orders[2].outcome", String.class)).isEqualTo("CANCELLED");
            assertThat(json.read("$.orders[2].orderTotal", Object.class)).isNull();
            assertThat(json.read("$.orders[3].outcome", String.class)).isEqualTo("REJECTED");
            assertThat(json.read("$.orders[3].rejectionReason", String.class))
                    .isEqualTo("quantity must be positive");
            assertThat(json.read("$.summary.processed", Integer.class)).isEqualTo(3);
            assertThat(json.read("$.summary.cancelled", Integer.class)).isEqualTo(1);
            assertThat(json.read("$.summary.rejected", Integer.class)).isEqualTo(1);
            assertThat(json.read("$.summary.totalSubtotal", Double.class)).isEqualTo(1215.00);
            assertThat(json.read("$.summary.totalDiscount", Double.class)).isEqualTo(54.00);
            assertThat(json.read("$.summary.totalTax", Double.class)).isEqualTo(92.88);
            assertThat(json.read("$.summary.totalSales", Double.class)).isEqualTo(1253.88);
            assertThat(json.read("$.report", String.class))
                    .startsWith("-".repeat(50) + "\nCUSTOMER ORDER PROCESSING REPORT\n")
                    .endsWith("Total sales: 1253.88\n" + "-".repeat(50) + "\n");
            assertThat(client.send(request, HttpResponse.BodyHandlers.ofString()).body())
                    .isEqualTo(response.body());
        }
    }

    @Test
    void unsupportedMethodsAndRoutesAreNotSuccessfulRuns() throws Exception {
        try (var client = HttpClient.newHttpClient()) {
            var wrongMethod = HttpRequest.newBuilder(endpoint("/api/orders/runs")).GET().build();
            assertThat(client.send(wrongMethod, HttpResponse.BodyHandlers.ofString()).statusCode())
                    .isEqualTo(405);
            var unknown = HttpRequest.newBuilder(endpoint("/api/orders/missing")).GET().build();
            assertThat(client.send(unknown, HttpResponse.BodyHandlers.ofString()).statusCode())
                    .isEqualTo(404);
        }
    }

    @Test
    void executionFailureReturnsProblemDetailWithoutInternalDetails() throws Exception {
        var service = mock(OrderProcessingService.class);
        when(service.run()).thenThrow(new IllegalStateException("Private path C:\\private\\orders"));
        var mvc = MockMvcBuilders.standaloneSetup(new OrderProcessingController(service))
                .setControllerAdvice(new OrderProcessingExceptionHandler()).build();
        var response = mvc.perform(post("/api/orders/runs"))
                .andExpect(status().isInternalServerError())
                .andExpect(content().contentTypeCompatibleWith("application/problem+json"))
                .andReturn().getResponse().getContentAsString();
        assertThat(response).contains("Order processing failed.")
                .doesNotContain("Private path", "C:\\", "stackTrace", "IllegalStateException");
    }

    private URI endpoint(String path) {
        return URI.create("http://localhost:" + port + path);
    }
}