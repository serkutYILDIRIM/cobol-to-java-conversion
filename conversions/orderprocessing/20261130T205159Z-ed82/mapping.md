# COBOL-to-Java mapping

All source references refer to
[OrderProcessing.CBL](../../../COBOL_PROGRAM/OrderProcessing.CBL). Java paths are
relative to `java/src/main/java/com/example/orderprocessing/`.

| COBOL location / responsibility | Java class / method / contract | Selected or supporting | Evidence / decision |
| --- | --- | --- | --- |
| `main-program`, 49-57 | `OrderProcessingController.run` -> `OrderProcessingService.run` / `process` | Selected | D1, D2 |
| Level-78 constants, 16-19 | `EmbeddedOrders.ORDER_COUNT`; rate and threshold constants in `OrderProcessingService` | Selected | Exact literals |
