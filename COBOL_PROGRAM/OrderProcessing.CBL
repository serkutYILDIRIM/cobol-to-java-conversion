       >>SOURCE FORMAT FREE
identification division.
program-id. OrderProcessing.

*> Self-contained order processing example with illustrative rates.
*> Compile with GnuCOBOL: cobc -x -free OrderProcessing.CBL

environment division.
configuration section.
repository.
    function all intrinsic.

data division.
working-storage section.
78 order-count          value 5.
78 discount-threshold   value 500.
78 discount-rate        value 0.10.
78 tax-rate             value 0.08.

01 order-table.
   05 customer-order occurs order-count times.
      10 order-id           pic 9(4).
      10 customer-name      pic x(25).
      10 product-name       pic x(20).
      10 order-quantity     pic 9(3).
      10 unit-price         pic 9(5)v99.
      10 order-status       pic x.
         88 order-active   value "A".
         88 order-cancelled value "C".

01 order-index          binary-long.
01 processed-count      pic 9(3) value zero.
01 rejected-count       pic 9(3) value zero.
01 cancelled-count      pic 9(3) value zero.
01 subtotal             pic 9(8)v99 value zero.
01 discount-amount      pic 9(8)v99 value zero.
01 taxable-amount       pic 9(8)v99 value zero.
01 tax-amount           pic 9(8)v99 value zero.
01 order-total          pic 9(8)v99 value zero.
01 total-subtotal       pic 9(10)v99 value zero.
01 total-discount       pic 9(10)v99 value zero.
01 total-tax            pic 9(10)v99 value zero.
01 total-sales          pic 9(10)v99 value zero.
01 formatted-amount     pic Z(9)9.99.
01 separator-line       pic x(50) value all "-".

procedure division.
main-program.
    perform prepare-sample-data
    perform print-header
    perform varying order-index from 1 by 1
        until order-index > order-count
        perform process-order
    end-perform
    perform print-summary
    stop run.
