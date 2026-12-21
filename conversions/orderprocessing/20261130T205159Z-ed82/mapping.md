# COBOL-to-Java mapping

All source references refer to
[OrderProcessing.CBL](../../../COBOL_PROGRAM/OrderProcessing.CBL). Java paths are
relative to `java/src/main/java/com/example/orderprocessing/`.

| COBOL location / responsibility | Java class / method / contract | Selected or supporting | Evidence / decision |
| --- | --- | --- | --- |
| `main-program`, 49-57 | `OrderProcessingController.run` -> `OrderProcessingService.run` / `process` | Selected | D1, D2 |
| Level-78 constants, 16-19 | `EmbeddedOrders.ORDER_COUNT`; rate and threshold constants in `OrderProcessingService` | Selected | Exact literals |
| `order-table`, 21-30 | `model.CustomerOrder` (fixed widths, PIC ranges, status conditions) | Selected | PIC clauses |
| `prepare-sample-data`, 59-94 | `model.EmbeddedOrders.orders` | Selected | Literal values preserved |
| Working counters and totals, 32-44 | Local variables of `OrderProcessingService.process` | Selected | New state per call |
| Loop, 52-55, and `process-order`, 102-127 | Loop in `process`; `isCancelled` check then `rejectionReason` | Selected | EVALUATE order preserved |
| `calculate-order`, 129-138 | Subtotal, discount, taxable, tax, and total in `process`; `rounded` | Selected | HALF_UP, D4 |
| `update-totals`, 140-145 | Accumulation in `process`; `Summary` | Selected | Processed orders only |
