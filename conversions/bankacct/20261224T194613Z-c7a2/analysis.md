# BANKACCT program analysis

## Evidence and scope

Full program. References below are line numbers in [BankAccountProcessing.CBL](../../../COBOL_PROGRAM/BankAccountProcessing.CBL). The source is fixed-format COBOL with an illustrative `cobc -x -fixed` command (1-15). The Environment Division has no file control; the Data Division is entirely working storage (17-173). All input is embedded in the procedure, output is English `DISPLAY` text, and execution has no date, file, database, copybook, external call, SQL, or CICS dependency. The report uses ASCII characters; no source or fixture encoding is required at runtime.

