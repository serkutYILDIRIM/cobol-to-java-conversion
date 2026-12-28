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