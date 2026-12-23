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

