      ******************************************************************
      * PROGRAM-ID   : BANKACCT                                        *
      * DESCRIPTION  : DAILY BANK ACCOUNT TRANSACTION PROCESSING       *
      *                - LOADS SAMPLE ACCOUNTS AND TRANSACTIONS        *
      *                - POSTS DEPOSITS, WITHDRAWALS AND TRANSFERS     *
      *                - REJECTS INVALID TRANSACTIONS WITH A REASON    *
      *                - APPLIES MONTHLY INTEREST AND SERVICE FEES     *
      *                - PRINTS ACCOUNTS RANKED BY CLOSING BALANCE     *
      *                - RECONCILES OPENING AND CLOSING TOTALS         *
      * INPUT/OUTPUT : NO FILES. DATA IS IN STORAGE, REPORT IS DISPLAY *
      * COMPILE      : cobc -x -fixed BankAccountProcessing.cbl        *
      * NOTE         : ALL NAMES, RATES AND FEES ARE ILLUSTRATIVE      *
      ******************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BANKACCT.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * BUSINESS CONSTANTS                                             *
       01  WS-CONSTANTS.
           05  WS-MAX-ACCOUNTS         PIC 9(02) VALUE 8.
           05  WS-MAX-TRANSACTIONS     PIC 9(02) VALUE 16.
           05  WS-SAVINGS-RATE-LOW     PIC V9(04) VALUE .0200.
           05  WS-SAVINGS-RATE-HIGH    PIC V9(04) VALUE .0350.
           05  WS-HIGH-RATE-LIMIT      PIC 9(07)V99 VALUE 10000.00.
           05  WS-MIN-CHECKING-BAL     PIC 9(07)V99 VALUE 500.00.
           05  WS-SERVICE-FEE          PIC 9(03)V99 VALUE 12.50.
           05  WS-TRANSFER-FEE         PIC 9(03)V99 VALUE 2.00.
           05  WS-DAILY-LIMIT          PIC 9(07)V99 VALUE 5000.00.

      * ACCOUNT MASTER TABLE                                           *
       01  WS-ACCOUNT-TABLE.
           05  WS-ACCOUNT OCCURS 8 TIMES.
               10  AC-NUMBER           PIC 9(06).
               10  AC-HOLDER           PIC X(20).
               10  AC-TYPE             PIC X(01).
                   88  AC-CHECKING     VALUE 'C'.
                   88  AC-SAVINGS      VALUE 'S'.
               10  AC-STATUS           PIC X(01).
                   88  AC-ACTIVE       VALUE 'A'.
                   88  AC-FROZEN       VALUE 'F'.
                   88  AC-CLOSED       VALUE 'X'.
               10  AC-BALANCE          PIC S9(09)V99.
               10  AC-OVERDRAFT        PIC 9(05)V99.
               10  AC-WITHDRAWN        PIC 9(09)V99.
               10  AC-TXN-COUNT        PIC 9(03).

      * TRANSACTION TABLE                                              *
       01  WS-TRANSACTION-TABLE.
           05  WS-TRANSACTION OCCURS 16 TIMES.
               10  TX-TYPE             PIC X(01).
                   88  TX-DEPOSIT      VALUE 'D'.
                   88  TX-WITHDRAWAL   VALUE 'W'.
                   88  TX-TRANSFER     VALUE 'T'.
                   88  TX-KNOWN-TYPE   VALUES 'D' 'W' 'T'.
               10  TX-FROM             PIC 9(06).
               10  TX-TO               PIC 9(06).
               10  TX-AMOUNT           PIC 9(07)V99.

      * INDEXES, SWITCHES AND WORK FIELDS                              *
       01  WS-SUBSCRIPTS.
           05  WS-AX                   PIC 9(02) VALUE ZERO.
           05  WS-TX                   PIC 9(02) VALUE ZERO.
           05  WS-FROM-IX              PIC 9(02) VALUE ZERO.
           05  WS-TO-IX                PIC 9(02) VALUE ZERO.
           05  WS-FOUND-IX             PIC 9(02) VALUE ZERO.
           05  WS-RX                   PIC 9(02) VALUE ZERO.
           05  WS-RY                   PIC 9(02) VALUE ZERO.
           05  WS-RY-NEXT              PIC 9(02) VALUE ZERO.
           05  WS-LAST-PASS            PIC 9(02) VALUE ZERO.

       01  WS-RANK-TABLE.
           05  WS-RANK OCCURS 8 TIMES  PIC 9(02).

       01  WS-SWITCHES.
           05  WS-VALID-SW             PIC X(01) VALUE 'Y'.
               88  TXN-VALID           VALUE 'Y'.
               88  TXN-INVALID         VALUE 'N'.

       01  WS-WORK-FIELDS.
           05  WS-SEARCH-NUMBER        PIC 9(06) VALUE ZERO.
           05  WS-REASON               PIC X(30) VALUE SPACES.
           05  WS-DEBIT-AMOUNT         PIC 9(09)V99 VALUE ZERO.
           05  WS-AVAILABLE            PIC S9(09)V99 VALUE ZERO.
           05  WS-NEW-WITHDRAWN        PIC 9(09)V99 VALUE ZERO.
           05  WS-INTEREST             PIC 9(07)V99 VALUE ZERO.
           05  WS-RATE                 PIC V9(04) VALUE ZERO.
           05  WS-SWAP                 PIC 9(02) VALUE ZERO.

      * CONTROL TOTALS                                                 *
       01  WS-TOTALS.
           05  WS-POSTED-COUNT         PIC 9(03) VALUE ZERO.
           05  WS-REJECTED-COUNT       PIC 9(03) VALUE ZERO.
           05  WS-OPENING-TOTAL        PIC S9(11)V99 VALUE ZERO.
           05  WS-CLOSING-TOTAL        PIC S9(11)V99 VALUE ZERO.
           05  WS-EXPECTED-TOTAL       PIC S9(11)V99 VALUE ZERO.
           05  WS-DEPOSIT-TOTAL        PIC 9(11)V99 VALUE ZERO.
           05  WS-WITHDRAWAL-TOTAL     PIC 9(11)V99 VALUE ZERO.
           05  WS-TRANSFER-TOTAL       PIC 9(11)V99 VALUE ZERO.
           05  WS-INTEREST-TOTAL       PIC 9(09)V99 VALUE ZERO.
           05  WS-FEE-TOTAL            PIC 9(09)V99 VALUE ZERO.

