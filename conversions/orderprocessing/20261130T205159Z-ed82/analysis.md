# Program analysis

All line references are to
[OrderProcessing.CBL](../../../COBOL_PROGRAM/OrderProcessing.CBL).

## Evidence and purpose

- Free-format source (`>>SOURCE FORMAT FREE`, line 1), PROGRAM-ID `OrderProcessing`
  (line 3). The header comment names GnuCOBOL: `cobc -x -free` (lines 5-6).
- `repository. function all intrinsic.` (lines 10-11); only `TRIM` is used.
- Purpose: a self-contained batch that loads five sample orders into working
  storage, classifies each as cancelled, rejected, or processed, prices processed
  orders with a threshold discount and tax, and prints a console report.
- Inputs: none. There is no ACCEPT, file, parameter, or environment access.
- Outputs: `DISPLAY` lines to standard output only.
- Assumptions, not source facts: ASCII-compatible encoding; GnuCOBOL default
  numeric DISPLAY and `ROUNDED` behavior (nearest, ties away from zero).

## Data definitions

| Source field | PIC / definition | Initialization / conditions | Java representation |
| --- | --- | --- | --- |
| `order-count` (16) | level 78, value 5 | Table size and loop bound | `EmbeddedOrders.ORDER_COUNT` |
| `discount-threshold` (17) | level 78, 500 | Inclusive lower bound (`>=`, 132) | `BigDecimal("500")` |
| `discount-rate` (18) | level 78, 0.10 | | `BigDecimal("0.10")` |
| `tax-rate` (19) | level 78, 0.08 | | `BigDecimal("0.08")` |
| `customer-order` (22) | OCCURS 5 | `INITIALIZE` (60), then literal moves | `List<CustomerOrder>` |
| `order-id` (23) | 9(4) unsigned | Displayed with leading zeros | `int` 0..9999 |
| `customer-name` (24) | X(25) | Space padded; `TRIM` on output | 25-character `String` |
| `product-name` (25) | X(20) | Space padded; `TRIM` on output | 20-character `String` |
| `order-quantity` (26) | 9(3) unsigned | Displayed as three digits | `int` 0..999 |
| `unit-price` (27) | 9(5)V99 unsigned | | `BigDecimal` scale 2, 0..99999.99 |
| `order-status` (28-30) | X; 88 `order-active` "A", `order-cancelled` "C" | Space after `INITIALIZE` | `char` |
| `order-index` (32) | binary-long | Loop subscript 1..5 | Loop variable |
| `processed/rejected/cancelled-count` (33-35) | 9(3), value zero | Displayed as three digits | Per-run `int` |
| `subtotal`, `discount-amount`, `taxable-amount`, `tax-amount`, `order-total` (36-40) | 9(8)V99, value zero | Recomputed for every processed order | Local `BigDecimal` scale 2 |
| `total-subtotal/discount/tax/sales` (41-44) | 9(10)V99, value zero | Accumulated | Per-run `BigDecimal` scale 2 |
| `formatted-amount` (45) | `Z(9)9.99` | Always passed through `TRIM` | Plain decimal string, two decimals |
| `separator-line` (46) | X(50), all "-" | | 50 hyphens |

No REDEFINES, COMP-3, signed fields, or nested OCCURS exist.

## Selected control flow and dependency closure

Scope is the full program (decision D1), so every paragraph is included.

1. `main-program` (49-57): `prepare-sample-data`, `print-header`, an inline
   `PERFORM VARYING order-index FROM 1 BY 1 UNTIL order-index > 5` calling
   `process-order`, then `print-summary` and `STOP RUN`.
2. `prepare-sample-data` (59-94): `INITIALIZE`, then literal moves for five orders.
3. `process-order` (102-127): `EVALUATE TRUE`, first matching branch wins:
   1. cancelled status: count cancelled, print `Order <id> cancelled`;
   2. status not active: count rejected, `rejected: invalid status`;
   3. quantity = 0: count rejected, `rejected: quantity must be positive`;
   4. unit price = 0: count rejected, `rejected: price must be positive`;
   5. otherwise `calculate-order`, `update-totals`, `print-order`.
   Each non-processed branch prints the separator line.
4. `calculate-order` (129-138), `update-totals` (140-145), `print-order`
   (147-162), `print-summary` (164-177).

There is no GO TO, PERFORM THRU, or fall-through between paragraphs: every
paragraph is reached only by PERFORM and `STOP RUN` precedes the first paragraph
boundary. There is no transaction-type dispatch; the EVALUATE classifies order
state and is not a selectable transaction entry point.

## External dependencies and I/O

None: no COPY/REPLACE, CALL, SQL, CICS, files, or FILE STATUS. Consequently there
is no EOF handling, no missing artifact, and no DAO in the Java application.

## Business rules and semantic risks

- Subtotal = quantity x unit price (130-131). Maximum 999 x 99999.99 =
  99,899,990.01, which fits 9(8)V99; no truncation is possible.
- Discount = subtotal x 0.10 `ROUNDED` when subtotal >= 500, otherwise zero
  (132-135). The product has three decimals; rounding is half away from zero.
- Taxable = subtotal - discount; tax = taxable x 0.08 `ROUNDED`; order total =
  taxable + tax (136-138). The maximum order total, 97,102,790.29, fits.
- Totals accumulate only for processed orders (140-145). With five table entries
  the 9(3) counters and 9(10)V99 totals cannot overflow. The Java service
  therefore rejects more than five orders instead of inventing overflow behavior.
- Classification precedence is as listed above; a cancelled order with zero
  quantity is reported as cancelled, not rejected. A space status is "invalid".
- With the embedded data, branches 2 (invalid status) and 4 (zero price) are
  never executed; they are still converted and tested from source inspection.
- `TRIM` removes leading and trailing spaces only. Amounts are edited with
  `Z(9)9.99` and trimmed, so zero prints as `0.00`.
- Line 161 has no space after the colon: `Order total:405.00`. This is preserved.
- An all-space name passed to `TRIM` is not reachable with the embedded data and
  its runtime result was not observed; Java yields an empty string (D4).

Source-derived results for the embedded data:

| Order | Outcome | Subtotal | Discount | Tax | Total |
| --- | --- | --- | --- | --- | --- |
| 1001 | processed | 375.00 | 0.00 | 30.00 | 405.00 |
| 1002 | processed | 540.00 | 54.00 | 38.88 | 524.88 |
| 1003 | cancelled | | | | |
| 1004 | rejected: quantity must be positive | | | | |
| 1005 | processed | 300.00 | 0.00 | 24.00 | 324.00 |

Summary: processed 3, cancelled 1, rejected 1; subtotal 1215.00, discount 54.00,
tax 92.88, total sales 1253.88.

## English output translations

All source messages and headings are already English. No translation is needed
and the report text is reproduced verbatim.

## Java API and data-access contracts

| Use case | Method and path | Request / validation | Response / status / errors | DAO contract |
| --- | --- | --- | --- | --- |
| Run the embedded order batch | `POST /api/orders/runs` | No body or parameters (D2) | 200 JSON `OrderProcessingRunResponse`; 405/404 for other methods/routes; generic 500 ProblemDetail on unexpected failure | Not applicable (D6) |

`OrderProcessingRunResponse`:

- `orders[]`: `orderId`, `customerName`, `productName` (trimmed as displayed),
  `quantity`, `unitPrice`, `outcome` (`PROCESSED`, `CANCELLED`, `REJECTED`),
  `rejectionReason` (null unless rejected), and `subtotal`, `discountAmount`,
  `taxAmount`, `orderTotal` (null unless processed).
- `summary`: `processed`, `cancelled`, `rejected`, `totalSubtotal`,
  `totalDiscount`, `totalTax`, `totalSales`.
- `report`: the complete console report, one LF after every line (D5).

Cancellations and rejections are business outcomes inside a 200 response, as in
the source, not HTTP errors. No clock, locale, or time zone affects the output.

## Verification design

Evidence source for every expectation is source inspection; no COBOL run exists.

| Case | Expected |
| --- | --- |
| Embedded batch | Table and summary above; exact report text |
| Discount boundary | 499.99 no discount; 500.00 discount 50.00 |
| Discount rounding tie | 500.05 -> 50.005 -> 50.01; tax 36.00; total 486.04 |
| Tax rounding | taxable 0.07 -> 0.01; taxable 0.06 -> 0.00 |
| Maximum field values | 999 x 99999.99 -> total 97102790.29 |
| Precedence | cancelled before quantity; invalid status before quantity; quantity before price; zero price rejected |
| Table capacity | More than five orders is refused |
| State isolation | Repeated and concurrent runs return identical results |
| HTTP | 200 JSON contract, 405, 404, generic 500 without internal detail |
