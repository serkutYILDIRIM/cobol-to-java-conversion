# Verification report

Status: Java-tested and source-reviewed; COBOL execution equivalence unverified.

## Environment and commands

- Environment: Windows amd64, Oracle JDK 21.0.10, locale `tr_TR`.
- Maven: Apache Maven 3.9.11 via the project's Maven Wrapper.
- From `java/`, `.\mvnw.cmd -B -ntp verify`: exit 0, 3 tests passed, no failures/errors/skips. Spring Boot packaged `target/bank-account-processing-0.0.1-SNAPSHOT.jar`. A Mockito dynamic-agent warning did not affect verification.
- Test reports: `java/target/surefire-reports/` (local build output).
- Packaged JAR smoke check: launched with `java -jar` on an ephemeral loopback port; the report endpoint returned HTTP 200, closing 49,847.89, and `RECONCILIATION: BALANCED`.
- Source SHA-256 matched the session baseline. `git add --dry-run` included the project and wrapper but not the generated build output.

