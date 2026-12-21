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
| `print-header`, 96-100 | `mapper.OrderReportFormatter.format` | Selected | Verbatim text |
| Non-processed DISPLAY lines, 105-122 | `OrderReportFormatter.format` switch | Selected | Verbatim text |
| `print-order`, 147-162 | `OrderReportFormatter.appendProcessedOrder` | Selected | Includes `Order total:` without a space |
| `print-summary`, 164-177 | `OrderReportFormatter.format` | Selected | Three-digit counters |
| `formatted-amount` and `TRIM`, 45, 149-176 | `OrderReportFormatter.amount`; `CustomerOrder.display*Name` | Selected | Spaces-only trim |
| `STOP RUN`, 57 | Normal return of the HTTP response | Selected | D5 |
| HTTP transport (new) | `dto.OrderProcessingRunResponse`, `exception.OrderProcessingExceptionHandler` | Supporting | D2, D5 |

## Excluded functionality

None from OrderProcessing. A DAO is not applicable because the source has no
external data access (D6). No persistence, replacement input data, new pricing
rules, or other supplied programs are included.

## Intentional differences

- `STOP RUN` returns a response instead of terminating the JVM.
- The report is returned as JSON text with LF after every line rather than
  written to a console with platform line endings (D5).
- Structured `orders` and `summary` JSON is additional output. Rejection reasons
  reuse the source wording; `outcome` values are new identifiers.
- Each request starts from fresh working storage, like a new program invocation.
- More than five orders are refused by the internal service entry point (D7);
  the source cannot express this case and it is unreachable over HTTP.
- No text was translated: the source output is already English.
- Rounding and all-space `TRIM` behavior are source-derived under D4, not
  confirmed by a COBOL run.
