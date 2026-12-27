# Verification report

Status: Java-tested and source-reviewed; COBOL execution equivalence unverified.

## Environment and commands

- Environment: Windows amd64, Oracle JDK 21.0.10, locale `tr_TR`.
- Maven: Apache Maven 3.9.11 via the project's Maven Wrapper.
- From `java/`, `.\mvnw.cmd -B -ntp verify`: exit 0, 3 tests passed, no failures/errors/skips. Spring Boot packaged `target/bank-account-processing-0.0.1-SNAPSHOT.jar`. A Mockito dynamic-agent warning did not affect verification.
- Test reports: `java/target/surefire-reports/` (local build output).
- Packaged JAR smoke check: launched with `java -jar` on an ephemeral loopback port; the report endpoint returned HTTP 200, closing 49,847.89, and `RECONCILIATION: BALANCED`.
- Source SHA-256 matched the session baseline. `git add --dry-run` included the project and wrapper but not the generated build output.

## Cases

| Scenario | Expected result and evidence source | Actual result | Status |
| --- | --- | --- | --- |
| Embedded batch via HTTP | Source-derived: exact rejection order, ranked balances and report widths; 7 posted, 9 rejected; closing 49,847.89 | Matched | Pass |
| Repeat HTTP request | Source reinitializes tables at startup; repeated invocations should return identical output | Both report bodies matched | Pass |
| Rejected transfer and debit boundaries | Source requires validation before posting and allows equality to the funds and principal-only daily limits | Closed target rejected without mutation; exact-limit transfer posted; the next debit was rejected | Pass |
| Month end and ranking | Source-derived: inclusive savings threshold, half-up cent rounding, checking fee below 500, and stable ties | Thresholds, rounding, service fee, and rank order matched | Pass |

## COBOL comparison

- Runtime/compiler/dialect: The source specifies fixed-format GnuCOBOL; `cobc` was not available in the environment.
- Input fixtures and invocation: Built-in accounts and transactions are present; COBOL was not executed.
- Compared outputs: Java results checked against source-derived expectations, not observed COBOL output.
- Allowed differences: UTF-8 HTTP response with LF line endings; HTTP 500 instead of COBOL exit code 1 on reconciliation failure.
- Equivalence conclusion: Direct comparison, including byte-for-byte COBOL report output, remains unverified.

## Delivery checks

- [x] Full behavior implemented; no external data dependencies or excluded paragraphs.
- [x] Controller and service are separate; no DAO is needed.
- [x] Monetary, fixed-width, transaction rejection, and per-request state behavior are tested.
- [x] The standalone Java project passes Maven Wrapper verification.
- [x] All new content is English and the original COBOL remains unchanged.
- [x] Verification evidence and limitations are recorded.
