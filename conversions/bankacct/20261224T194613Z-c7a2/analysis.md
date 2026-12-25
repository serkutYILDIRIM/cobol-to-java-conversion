# BANKACCT program analysis

## Evidence and scope

Full program. References below are line numbers in [BankAccountProcessing.CBL](../../../COBOL_PROGRAM/BankAccountProcessing.CBL). The source is fixed-format COBOL with an illustrative `cobc -x -fixed` command (1-15). The Environment Division has no file control; the Data Division is entirely working storage (17-173). All input is embedded in the procedure, output is English `DISPLAY` text, and execution has no date, file, database, copybook, external call, SQL, or CICS dependency. The report uses ASCII characters; no source or fixture encoding is required at runtime.

## Data and control flow

| Source | Semantics and Java representation |
| --- | --- |
| 22-31 | Eight accounts, sixteen transactions; exact decimal rates, thresholds, and fees. |
| 34-48 | `OCCURS 8`: six-digit account ID, 20-character holder, checking/savings (`C/S`), active/frozen/closed (`A/F/X`), signed nine-digit balance with two decimals, unsigned overdraft and daily withdrawals with two decimals, three-digit transaction count. Model codes as enums, money as `BigDecimal`, identifiers and counts as integers. |
| 51-60 | `OCCURS 16`: one-character discriminator, two six-digit IDs, unsigned seven-digit amount with two implied decimals. Decode embedded literals positionally; retain unknown types and unused zero IDs. |
| 63-105 | Initially zero work fields and control totals, validity switch and reason. Java confines state to each run and branches on the first rejection reason. Totals use two decimals and counts are integral. |
| 108-173 | Fixed-width `DISPLAY` groups, space padding, zero-suppressed numbers, grouped amounts, floating minus, and zero-filled summary counts. Preserve line order and field widths; use LF line endings and UTF-8 in HTTP. |

- `0000` invokes initialization, posting, month end, account ranking/reporting, and reconciliation in order, then stops. `1000/1100/1200` initialize working tables, load fixture values, and sum opening balances. Main and initialization start at lines 175-241. No `PERFORM THRU`, `GO TO`, or implicit continuation past `STOP RUN`.
- `2000/2100/2200/2250/2300/2400` iterate in fixture order and select the first failure: unknown type, zero amount, self-transfer, missing or inactive debit source, daily limit, insufficient funds, missing or closed target. Source validation precedes target validation. Frozen targets may receive money; frozen sources may not debit. The daily limit includes withdrawal/transfer principal only; available funds include overdraft and must cover the transfer fee. Equality to either limit is allowed.
- `2500/2900` mutate only after validation, update the relevant account counts and aggregate totals, and report every decision. A transfer debits principal plus fee, credits principal, and counts once on each account. Rejections leave balances and daily usage unchanged (243-376).
- `3000/3100/3200` apply adjustments only to active accounts. Savings rate is 3.5% at or above 10,000.00 and 2% below, divided by 12 and rounded to cents (`HALF_UP` for the nonnegative savings balances); active checking below 500.00 incurs 12.50 without a funds check. On the supplied run, no checking fee is triggered (379-405).
- `4000/4100/4200` produce a stable descending balance order (strict-less-than swaps retain ties), display all accounts, and accumulate closing balances. `5000` compares closing to opening plus deposits minus withdrawals plus interest minus all fees. Transfer principal is internal and omitted from that equation. An imbalance explicitly sets `RETURN-CODE` to 1 (408-508).

Fixed-width numeric overflow in COBOL storage is not emulated as a general-purpose rules engine: the embedded data keeps intermediate and edited numeric magnitudes within their fields. There is no public path to supply larger or differently encoded records. All displayed source text is already English.

## Java API and verification design

`GET /api/bank-accounts/report` accepts no input and recomputes the built-in batch on every request. The response DTO is the fixed-width report itself (`200`, `text/plain; charset=UTF-8`). Transaction rejections are expected report rows, not HTTP errors. An imbalance maps `RETURN-CODE = 1` to a logged `500 application/problem+json` response including the generated report. There is no DAO or persistence. The HTTP envelope and consistent LF line endings are intentional adaptations.

Source-derived test expectations: 7 posted and 9 rejected; opening 48,871.25, deposits 1,750.00, withdrawals 850.00, internal transfers 4,250.25, interest 82.65, fees 6.00, and balanced closing 49,847.90. Test all report rows and rejection ordering on the embedded data, report widths and amounts, repeatability across requests, and internal rule cases for checking fees, the interest threshold and rounding, stable ranking, rejected-transfer atomicity, and exact daily and available-funds limits.
