# COBOL-to-Java mapping

| COBOL location / responsibility | Java class / method / contract | Selected or supporting | Evidence / decision |
| --- | --- | --- | --- |
| `0000`, `1000`, `2000`, `3000`, `4000`, `5000` | `BankAccountService` orchestrates a fresh batch, ranks closing balances, and reconciles totals | Selected | [Analysis](analysis.md) |
| `1100`, `1200`, working-storage tables and level-88s | `SampleBatch` and `BankBatch` model records and codes | Supporting | Embedded fixture values and record layouts |
| `2100`-`2500` | `BankAccountService` validates and posts each transaction | Selected | First failing reason wins |
| `3100`, `3200`, `4100` | `BankAccountService` applies month end and stable sorting | Selected | Exact monetary operations |
| `2900`, `4200`, `5000` report output | `BankReportFormatter` renders transaction rows, ranked accounts, and summary | Selected | Fixed-width `DISPLAY` groups |
| `DISPLAY`, `STOP RUN`, `RETURN-CODE` | `BankAccountController` returns the report; `ReconciliationAdvice` translates imbalance | Supporting | HTTP adaptation, no DAO |

## Excluded functionality

None from the original program.

## Intentional differences

The report is served over HTTP with UTF-8 and LF line endings. An imbalance
returns HTTP 500 rather than terminating the server. No language translations
or business-rule corrections are needed.
