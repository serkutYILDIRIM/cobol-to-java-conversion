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
