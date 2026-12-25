# COBOL-to-Java mapping

| COBOL location / responsibility | Java class / method / contract | Selected or supporting | Evidence / decision |
| --- | --- | --- | --- |
| `0000`, `1000`, `2000`, `3000`, `4000`, `5000` | `BankAccountService` orchestrates a fresh batch, ranks closing balances, and reconciles totals | Selected | [Analysis](analysis.md) |
| `1100`, `1200`, working-storage tables and level-88s | `SampleBatch` and `BankBatch` model records and codes | Supporting | Embedded 