# BANKACCT: Bank Account Processing

Java 21 / Spring Boot 4.1.1 conversion of the full COBOL `BANKACCT` sample batch.
Each run starts with the original eight accounts and sixteen transactions. It
validates and posts deposits, withdrawals, and transfers, applies month-end
interest and fees, ranks accounts, and reconciles closing totals. It needs no
database, input files, external services, or runtime COBOL installation.

## Build and run

From this directory, with a full JDK 21 installed:

```powershell
.\mvnw.cmd verify
.\mvnw.cmd spring-boot:run
```

On macOS/Linux use `sh mvnw verify` and `sh mvnw spring-boot:run`. Maven Wrapper
downloads pinned Maven 3.9.11 and dependencies on first use. Set `JAVA_HOME` if
Java cannot be found on `PATH`. Stop the server with Ctrl+C.

To run the executable JAR after verification (Windows):

```powershell
java -jar .\target\bank-account-processing-0.0.1-SNAPSHOT.jar
```

## Report endpoint

```powershell
curl.exe -fsS http://localhost:8080/api/bank-accounts/report
```

`GET /api/bank-accounts/report` uses no request parameters or body. It returns
the report as UTF-8 `text/plain` with LF line endings and HTTP 200, including
ordinary transaction rejections. A reconciliation failure returns HTTP 500
with `application/problem+json` and the failed report in the `report` property.
For the supplied batch, the result is 7 posted, 9 rejected, and a reconciled
closing balance of 49,847.89. Requests never persist changes or affect later runs.
Port 8080 can be overridden with `--server.port=<port>` or `SERVER_PORT`.

See [verification](../verification.md) for tests and COBOL comparison limits.

## Publish to Git

Commit the whole `conversions/bankacct/20261224T194613Z-c7a2/` directory: the
four session documents and this Java project, including `src/` (source,
configuration, and tests), `pom.xml`, `README.md`, `.gitignore`, both wrapper
scripts, and `.mvn/wrapper/`. Do not commit `target/`, built JARs, test reports,
or IDE files. The original COBOL is already tracked and was not changed. A
deployment can build the JAR from the committed source; publish the JAR as a
build artifact rather than adding it to Git.

## Wrapper provenance

The wrapper scripts are Apache Maven Wrapper 3.3.4 (only-script distribution).
Their license and notice files are retained under `.mvn/wrapper/`.
