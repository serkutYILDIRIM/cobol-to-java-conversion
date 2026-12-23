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

      * REPORT LINES                                                   *
       01  WS-SEPARATOR                PIC X(72) VALUE ALL '-'.
       01  WS-DOUBLE-LINE              PIC X(72) VALUE ALL '='.

       01  WS-TXN-HEADING.
           05  FILLER                  PIC X(04) VALUE 'NO'.
           05  FILLER                  PIC X(12) VALUE 'TYPE'.
           05  FILLER                  PIC X(08) VALUE 'FROM'.
           05  FILLER                  PIC X(08) VALUE 'TO'.
           05  FILLER                  PIC X(14) VALUE '      AMOUNT'.
           05  FILLER                  PIC X(26) VALUE 'RESULT'.

       01  WS-TXN-LINE.
           05  TL-NUMBER               PIC Z9.
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  TL-TYPE                 PIC X(10).
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  TL-FROM                 PIC Z(06).
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  TL-TO                   PIC Z(06).
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  TL-AMOUNT               PIC Z,ZZZ,ZZ9.99.
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  TL-RESULT               PIC X(30).

       01  WS-ACC-HEADING.
           05  FILLER                  PIC X(06) VALUE 'RANK'.
           05  FILLER                  PIC X(08) VALUE 'NUMBER'.
           05  FILLER                  PIC X(22) VALUE 'HOLDER'.
           05  FILLER                  PIC X(10) VALUE 'TYPE'.
           05  FILLER                  PIC X(08) VALUE 'STATUS'.
           05  FILLER                  PIC X(05) VALUE 'TXNS'.
           05  FILLER                  PIC X(13) VALUE
               '      BALANCE'.

       01  WS-ACC-LINE.
           05  AL-RANK                 PIC Z9.
           05  FILLER                  PIC X(04) VALUE SPACES.
           05  AL-NUMBER               PIC 9(06).
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  AL-HOLDER               PIC X(20).
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  AL-TYPE                 PIC X(08).
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  AL-STATUS               PIC X(06).
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  AL-COUNT                PIC ZZ9.
           05  FILLER                  PIC X(02) VALUE SPACES.
           05  AL-BALANCE              PIC --,---,--9.99.

       01  WS-TOTAL-LINE.
           05  SL-LABEL                PIC X(30).
           05  SL-AMOUNT               PIC --,---,---,--9.99.

       PROCEDURE DIVISION.
      *================================================================*
       0000-MAIN-PROCESS.
           PERFORM 1000-INITIALIZE
           PERFORM 2000-PROCESS-TRANSACTIONS
           PERFORM 3000-MONTH-END-PROCESSING
           PERFORM 4000-PRINT-ACCOUNTS
           PERFORM 5000-PRINT-SUMMARY
           STOP RUN.

      *================================================================*
       1000-INITIALIZE.
           INITIALIZE WS-ACCOUNT-TABLE
           INITIALIZE WS-TRANSACTION-TABLE
           PERFORM 1100-LOAD-ACCOUNTS
           PERFORM 1200-LOAD-TRANSACTIONS
           PERFORM VARYING WS-AX FROM 1 BY 1
               UNTIL WS-AX > WS-MAX-ACCOUNTS
               ADD AC-BALANCE(WS-AX) TO WS-OPENING-TOTAL
           END-PERFORM.

       1100-LOAD-ACCOUNTS.
      * POSITIONS 27-28 OF AN ACCOUNT ENTRY HOLD ITS TYPE AND STATUS
           MOVE 100001              TO AC-NUMBER(1)
           MOVE 'SAMPLE HOLDER A'   TO AC-HOLDER(1)
           MOVE 'CA'                TO WS-ACCOUNT(1)(27:2)
           MOVE 2500.00             TO AC-BALANCE(1)
           MOVE 500.00              TO AC-OVERDRAFT(1)
           MOVE 100002              TO AC-NUMBER(2)
           MOVE 'SAMPLE HOLDER B'   TO AC-HOLDER(2)
           MOVE 'SA'                TO WS-ACCOUNT(2)(27:2)
           MOVE 15000.00            TO AC-BALANCE(2)
           MOVE 100003              TO AC-NUMBER(3)
           MOVE 'SAMPLE HOLDER C'   TO AC-HOLDER(3)
           MOVE 'CA'                TO WS-ACCOUNT(3)(27:2)
           MOVE 320.75              TO AC-BALANCE(3)
           MOVE 200.00              TO AC-OVERDRAFT(3)
           MOVE 100004              TO AC-NUMBER(4)
           MOVE 'SAMPLE HOLDER D'   TO AC-HOLDER(4)
           MOVE 'SA'                TO WS-ACCOUNT(4)(27:2)
           MOVE 4800.50             TO AC-BALANCE(4)
           MOVE 100005              TO AC-NUMBER(5)
           MOVE 'SAMPLE HOLDER E'   TO AC-HOLDER(5)
           MOVE 'CF'                TO WS-ACCOUNT(5)(27:2)
           MOVE 7100.00             TO AC-BALANCE(5)
           MOVE 100006              TO AC-NUMBER(6)
           MOVE 'SAMPLE HOLDER F'   TO AC-HOLDER(6)
           MOVE 'CX'                TO WS-ACCOUNT(6)(27:2)
           MOVE ZERO                TO AC-BALANCE(6)
           MOVE 100007              TO AC-NUMBER(7)
           MOVE 'SAMPLE HOLDER G'   TO AC-HOLDER(7)
           MOVE 'CA'                TO WS-ACCOUNT(7)(27:2)
           MOVE 9200.00             TO AC-BALANCE(7)
           MOVE 1000.00             TO AC-OVERDRAFT(7)
           MOVE 100008              TO AC-NUMBER(8)
           MOVE 'SAMPLE HOLDER H'   TO AC-HOLDER(8)
           MOVE 'SA'                TO WS-ACCOUNT(8)(27:2)
           MOVE 9950.00             TO AC-BALANCE(8).

      * LAYOUT: TYPE(1) FROM(6) TO(6) AMOUNT(7V99)                     *
       1200-LOAD-TRANSACTIONS.
           MOVE 'D000000100001000125000' TO WS-TRANSACTION(1)
           MOVE 'W100001000000000040000' TO WS-TRANSACTION(2)
           MOVE 'T100002100004000200000' TO WS-TRANSACTION(3)
           MOVE 'W100003000000000045000' TO WS-TRANSACTION(4)
           MOVE 'W100003000000000010000' TO WS-TRANSACTION(5)
           MOVE 'D000000100005000050000' TO WS-TRANSACTION(6)
           MOVE 'W100005000000000010000' TO WS-TRANSACTION(7)
           MOVE 'D000000100006000030000' TO WS-TRANSACTION(8)
           MOVE 'T100007100008000150000' TO WS-TRANSACTION(9)
           MOVE 'W100007000000000400000' TO WS-TRANSACTION(10)
           MOVE 'W100004000000000900000' TO WS-TRANSACTION(11)
           MOVE 'D000000999999000010000' TO WS-TRANSACTION(12)
           MOVE 'T100001100001000010000' TO WS-TRANSACTION(13)
           MOVE 'D000000100008000000000' TO WS-TRANSACTION(14)
           MOVE 'Q100001000000000005000' TO WS-TRANSACTION(15)
           MOVE 'T100001100003000075025' TO WS-TRANSACTION(16).

      *================================================================*
       2000-PROCESS-TRANSACTIONS.
           DISPLAY WS-DOUBLE-LINE
           DISPLAY 'DAILY BANK ACCOUNT TRANSACTION REPORT'
           DISPLAY WS-DOUBLE-LINE
           DISPLAY WS-TXN-HEADING
           DISPLAY WS-SEPARATOR
           PERFORM VARYING WS-TX FROM 1 BY 1
               UNTIL WS-TX > WS-MAX-TRANSACTIONS
               PERFORM 2100-VALIDATE-TRANSACTION
               IF TXN-VALID
                   PERFORM 2500-POST-TRANSACTION
               ELSE
                   ADD 1 TO WS-REJECTED-COUNT
               END-IF
               PERFORM 2900-PRINT-TRANSACTION
           END-PERFORM
           DISPLAY WS-SEPARATOR.

      * THE FIRST FAILING RULE DETERMINES THE REJECTION REASON         *
       2100-VALIDATE-TRANSACTION.
           SET TXN-VALID TO TRUE
           MOVE 'POSTED' TO WS-REASON
           MOVE ZERO TO WS-FROM-IX
           MOVE ZERO TO WS-TO-IX
           EVALUATE TRUE
               WHEN NOT TX-KNOWN-TYPE(WS-TX)
                   MOVE 'UNKNOWN TRANSACTION TYPE' TO WS-REASON
                   SET TXN-INVALID TO TRUE
               WHEN TX-AMOUNT(WS-TX) = ZERO
                   MOVE 'AMOUNT MUST BE POSITIVE' TO WS-REASON
                   SET TXN-INVALID TO TRUE
               WHEN TX-TRANSFER(WS-TX)
                AND TX-FROM(WS-TX) = TX-TO(WS-TX)
                   MOVE 'SAME ACCOUNT TRANSFER' TO WS-REASON
                   SET TXN-INVALID TO TRUE
           END-EVALUATE
           IF TXN-VALID AND NOT TX-DEPOSIT(WS-TX)
               PERFORM 2200-VALIDATE-SOURCE
           END-IF
           IF TXN-VALID AND NOT TX-WITHDRAWAL(WS-TX)
               PERFORM 2300-VALIDATE-TARGET
           END-IF.

       2200-VALIDATE-SOURCE.
           MOVE TX-FROM(WS-TX) TO WS-SEARCH-NUMBER
           PERFORM 2400-FIND-ACCOUNT
           MOVE WS-FOUND-IX TO WS-FROM-IX
           IF WS-FROM-IX = ZERO
               MOVE 'SOURCE ACCOUNT NOT FOUND' TO WS-REASON
               SET TXN-INVALID TO TRUE
           ELSE
               IF NOT AC-ACTIVE(WS-FROM-IX)
                   MOVE 'SOURCE ACCOUNT NOT ACTIVE' TO WS-REASON
                   SET TXN-INVALID TO TRUE
               ELSE
                   PERFORM 2250-CHECK-FUNDS
               END-IF
           END-IF.

      * THE DAILY LIMIT EXCLUDES FEES; AVAILABLE FUNDS MUST COVER THEM *
       2250-CHECK-FUNDS.
           MOVE TX-AMOUNT(WS-TX) TO WS-DEBIT-AMOUNT
           IF TX-TRANSFER(WS-TX)
               ADD WS-TRANSFER-FEE TO WS-DEBIT-AMOUNT
           END-IF
           COMPUTE WS-AVAILABLE =
               AC-BALANCE(WS-FROM-IX) + AC-OVERDRAFT(WS-FROM-IX)
           COMPUTE WS-NEW-WITHDRAWN =
               AC-WITHDRAWN(WS-FROM-IX) + TX-AMOUNT(WS-TX)
           IF WS-NEW-WITHDRAWN > WS-DAILY-LIMIT
               MOVE 'DAILY LIMIT EXCEEDED' TO WS-REASON
               SET TXN-INVALID TO TRUE
           ELSE
               IF WS-DEBIT-AMOUNT > WS-AVAILABLE
                   MOVE 'INSUFFICIENT FUNDS' TO WS-REASON
                   SET TXN-INVALID TO TRUE
               END-IF
           END-IF.

      * FROZEN ACCOUNTS MAY RECEIVE MONEY; CLOSED ACCOUNTS MAY NOT     *
       2300-VALIDATE-TARGET.
           MOVE TX-TO(WS-TX) TO WS-SEARCH-NUMBER
           PERFORM 2400-FIND-ACCOUNT
           MOVE WS-FOUND-IX TO WS-TO-IX
           IF WS-TO-IX = ZERO
               MOVE 'TARGET ACCOUNT NOT FOUND' TO WS-REASON
               SET TXN-INVALID TO TRUE
           ELSE
               IF AC-CLOSED(WS-TO-IX)
                   MOVE 'TARGET ACCOUNT CLOSED' TO WS-REASON
                   SET TXN-INVALID TO TRUE
               END-IF
           END-IF.

       2400-FIND-ACCOUNT.
           MOVE ZERO TO WS-FOUND-IX
           PERFORM VARYING WS-AX FROM 1 BY 1
               UNTIL WS-AX > WS-MAX-ACCOUNTS OR WS-FOUND-IX > ZERO
               IF AC-NUMBER(WS-AX) = WS-SEARCH-NUMBER
                   MOVE WS-AX TO WS-FOUND-IX
               END-IF
           END-PERFORM.

       2500-POST-TRANSACTION.
           ADD 1 TO WS-POSTED-COUNT
           IF WS-FROM-IX > ZERO
               SUBTRACT WS-DEBIT-AMOUNT FROM AC-BALANCE(WS-FROM-IX)
               MOVE WS-NEW-WITHDRAWN TO AC-WITHDRAWN(WS-FROM-IX)
               ADD 1 TO AC-TXN-COUNT(WS-FROM-IX)
           END-IF
           IF WS-TO-IX > ZERO
               ADD TX-AMOUNT(WS-TX) TO AC-BALANCE(WS-TO-IX)
               ADD 1 TO AC-TXN-COUNT(WS-TO-IX)
           END-IF
           EVALUATE TRUE
               WHEN TX-DEPOSIT(WS-TX)
                   ADD TX-AMOUNT(WS-TX) TO WS-DEPOSIT-TOTAL
               WHEN TX-WITHDRAWAL(WS-TX)
                   ADD TX-AMOUNT(WS-TX) TO WS-WITHDRAWAL-TOTAL
               WHEN TX-TRANSFER(WS-TX)
                   ADD TX-AMOUNT(WS-TX) TO WS-TRANSFER-TOTAL
                   ADD WS-TRANSFER-FEE TO WS-FEE-TOTAL
           END-EVALUATE.

       2900-PRINT-TRANSACTION.
           MOVE WS-TX TO TL-NUMBER
           EVALUATE TRUE
               WHEN TX-DEPOSIT(WS-TX)
                   MOVE 'DEPOSIT' TO TL-TYPE
               WHEN TX-WITHDRAWAL(WS-TX)
                   MOVE 'WITHDRAWAL' TO TL-TYPE
               WHEN TX-TRANSFER(WS-TX)
                   MOVE 'TRANSFER' TO TL-TYPE
               WHEN OTHER
                   MOVE 'UNKNOWN' TO TL-TYPE
           END-EVALUATE
           MOVE TX-FROM(WS-TX) TO TL-FROM
           MOVE TX-TO(WS-TX) TO TL-TO
           MOVE TX-AMOUNT(WS-TX) TO TL-AMOUNT
           MOVE WS-REASON TO TL-RESULT
           DISPLAY WS-TXN-LINE.

      *================================================================*
       3000-MONTH-END-PROCESSING.
           PERFORM VARYING WS-AX FROM 1 BY 1
               UNTIL WS-AX > WS-MAX-ACCOUNTS
               IF AC-ACTIVE(WS-AX)
                   IF AC-SAVINGS(WS-AX)
                       PERFORM 3100-APPLY-INTEREST
                   ELSE
                       PERFORM 3200-APPLY-SERVICE-FEE
                   END-IF
               END-IF
           END-PERFORM.

       3100-APPLY-INTEREST.
           IF AC-BALANCE(WS-AX) >= WS-HIGH-RATE-LIMIT
               MOVE WS-SAVINGS-RATE-HIGH TO WS-RATE
           ELSE
               MOVE WS-SAVINGS-RATE-LOW TO WS-RATE
           END-IF
           COMPUTE WS-INTEREST ROUNDED =
               AC-BALANCE(WS-AX) * WS-RATE / 12
           ADD WS-INTEREST TO AC-BALANCE(WS-AX)
           ADD WS-INTEREST TO WS-INTEREST-TOTAL.

       3200-APPLY-SERVICE-FEE.
           IF AC-BALANCE(WS-AX) < WS-MIN-CHECKING-BAL
               SUBTRACT WS-SERVICE-FEE FROM AC-BALANCE(WS-AX)
               ADD WS-SERVICE-FEE TO WS-FEE-TOTAL
           END-IF.

      *================================================================*
       4000-PRINT-ACCOUNTS.
           PERFORM 4100-RANK-ACCOUNTS
           DISPLAY SPACE
           DISPLAY 'ACCOUNTS RANKED BY CLOSING BALANCE'
           DISPLAY WS-SEPARATOR
           DISPLAY WS-ACC-HEADING
           DISPLAY WS-SEPARATOR
           PERFORM VARYING WS-RX FROM 1 BY 1
               UNTIL WS-RX > WS-MAX-ACCOUNTS
               MOVE WS-RANK(WS-RX) TO WS-AX
               PERFORM 4200-PRINT-ACCOUNT-LINE
           END-PERFORM
           DISPLAY WS-SEPARATOR.

      * BUBBLE SORT OF SUBSCRIPTS, DESCENDING BY BALANCE               *
       4100-RANK-ACCOUNTS.
           PERFORM VARYING WS-RX FROM 1 BY 1
               UNTIL WS-RX > WS-MAX-ACCOUNTS
               MOVE WS-RX TO WS-RANK(WS-RX)
           END-PERFORM
           PERFORM VARYING WS-RX FROM 1 BY 1
               UNTIL WS-RX >= WS-MAX-ACCOUNTS
               COMPUTE WS-LAST-PASS = WS-MAX-ACCOUNTS - WS-RX
               PERFORM VARYING WS-RY FROM 1 BY 1
                   UNTIL WS-RY > WS-LAST-PASS
                   COMPUTE WS-RY-NEXT = WS-RY + 1
                   MOVE WS-RANK(WS-RY) TO WS-AX
                   MOVE WS-RANK(WS-RY-NEXT) TO WS-SWAP
                   IF AC-BALANCE(WS-AX) < AC-BALANCE(WS-SWAP)
                       MOVE WS-SWAP TO WS-RANK(WS-RY)
                       MOVE WS-AX TO WS-RANK(WS-RY-NEXT)
                   END-IF
               END-PERFORM
           END-PERFORM.

       4200-PRINT-ACCOUNT-LINE.
           MOVE WS-RX TO AL-RANK
           MOVE AC-NUMBER(WS-AX) TO AL-NUMBER
           MOVE AC-HOLDER(WS-AX) TO AL-HOLDER
           IF AC-SAVINGS(WS-AX)
               MOVE 'SAVINGS' TO AL-TYPE
           ELSE
               MOVE 'CHECKING' TO AL-TYPE
           END-IF
           EVALUATE TRUE
               WHEN AC-ACTIVE(WS-AX)
                   MOVE 'ACTIVE' TO AL-STATUS
               WHEN AC-FROZEN(WS-AX)
                   MOVE 'FROZEN' TO AL-STATUS
               WHEN OTHER
                   MOVE 'CLOSED' TO AL-STATUS
           END-EVALUATE
           MOVE AC-TXN-COUNT(WS-AX) TO AL-COUNT
           MOVE AC-BALANCE(WS-AX) TO AL-BALANCE
           DISPLAY WS-ACC-LINE
           ADD AC-BALANCE(WS-AX) TO WS-CLOSING-TOTAL.

      *================================================================*
       5000-PRINT-SUMMARY.
           COMPUTE WS-EXPECTED-TOTAL = WS-OPENING-TOTAL
               + WS-DEPOSIT-TOTAL - WS-WITHDRAWAL-TOTAL
               + WS-INTEREST-TOTAL - WS-FEE-TOTAL
           DISPLAY SPACE
           DISPLAY 'CONTROL TOTALS'
           DISPLAY WS-SEPARATOR
           DISPLAY 'TRANSACTIONS POSTED   : ' WS-POSTED-COUNT
           DISPLAY 'TRANSACTIONS REJECTED : ' WS-REJECTED-COUNT
           MOVE 'OPENING BALANCE TOTAL' TO SL-LABEL
           MOVE WS-OPENING-TOTAL TO SL-AMOUNT
           DISPLAY WS-TOTAL-LINE
           MOVE 'DEPOSITS' TO SL-LABEL
           MOVE WS-DEPOSIT-TOTAL TO SL-AMOUNT
           DISPLAY WS-TOTAL-LINE
           MOVE 'WITHDRAWALS' TO SL-LABEL
           MOVE WS-WITHDRAWAL-TOTAL TO SL-AMOUNT
           DISPLAY WS-TOTAL-LINE
           MOVE 'TRANSFERS (INTERNAL)' TO SL-LABEL
           MOVE WS-TRANSFER-TOTAL TO SL-AMOUNT
           DISPLAY WS-TOTAL-LINE
           MOVE 'INTEREST PAID' TO SL-LABEL
           MOVE WS-INTEREST-TOTAL TO SL-AMOUNT
           DISPLAY WS-TOTAL-LINE
           MOVE 'FEES CHARGED' TO SL-LABEL
           MOVE WS-FEE-TOTAL TO SL-AMOUNT
           DISPLAY WS-TOTAL-LINE
           MOVE 'CLOSING BALANCE TOTAL' TO SL-LABEL
           MOVE WS-CLOSING-TOTAL TO SL-AMOUNT
           DISPLAY WS-TOTAL-LINE
           DISPLAY WS-SEPARATOR
           IF WS-CLOSING-TOTAL = WS-EXPECTED-TOTAL
               DISPLAY 'RECONCILIATION: BALANCED'
           ELSE
               DISPLAY 'RECONCILIATION: OUT OF BALANCE'
               MOVE 1 TO RETURN-CODE
           END-IF
           DISPLAY WS-DOUBLE-LINE.
