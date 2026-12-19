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
