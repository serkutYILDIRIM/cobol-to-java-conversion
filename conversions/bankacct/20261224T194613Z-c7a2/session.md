# Conversion session

Status: full conversion implemented and Java-verified

## Identity

- Session ID: 20261224T194613Z-c7a2
- Source path: `COBOL_PROGRAM/BankAccountProcessing.CBL`
- PROGRAM-ID: `BANKACCT`
- Source SHA-256: `8374A1324147EEA96B4E034F77DDAC5EAAB480767E6FD1ACB51ACB252796BC85`
- Dependency paths and hashes: None; all input records are embedded in the entry program.
- Compiler/dialect and encoding: The source header gives a `cobc -x -fixed` compile example; actual compiler/dialect and encoding are unverified.

## User-selected scope

- Mode: Full.
- Selected identifiers: All `BANKACCT` paragraphs.
- User's scope statement: Convert the entire program and identify which files to push afterward.
- Required supporting behavior: Embedded fixtures, ordered transaction validation and posting, month end, stable ranking, fixed-width reporting, and reconciliation.
- Explicit exclusions: None from the COBOL program. No new input channels or persistence.

## Decisions and open questions

| ID | Source evidence / question | User answer or established requirement | Status / effect |
| --- | --- | --- | --- |
| SCOPE | Which behavior should be converted? | Full program. | Resolved. |
| HTTP | The COBOL program has no external inputs (source lines 1-15, 187-241). | Recompute the embedded batch without request data and return the report as plain text. | Resolved; no business change. |

## Progress

- Analysis: Complete; see [analysis.md](analysis.md).
- Contract definition: Complete.
- Implementation: Complete; see the [Java project](java/README.md).
- Verification: Passed on Java; see [verification.md](verification.md).
- Remaining limitations: COBOL execution equivalence is unverified.
