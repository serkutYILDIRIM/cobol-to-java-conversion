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

