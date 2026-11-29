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

prepare-sample-data.
    initialize order-table
    move 1001 to order-id(1)
    move "Sample Customer A" to customer-name(1)
    move "Office Chair" to product-name(1)
    move 3 to order-quantity(1)
    move 125.00 to unit-price(1)
    set order-active(1) to true

    move 1002 to order-id(2)
    move "Sample Customer B" to customer-name(2)
    move "Desk Lamp" to product-name(2)
    move 12 to order-quantity(2)
    move 45.00 to unit-price(2)
    set order-active(2) to true

    move 1003 to order-id(3)
    move "Sample Customer C" to customer-name(3)
    move "Bookshelf" to product-name(3)
    move 2 to order-quantity(3)
    move 180.00 to unit-price(3)
    set order-cancelled(3) to true

    move 1004 to order-id(4)
    move "Sample Customer D" to customer-name(4)
    move "Notebook" to product-name(4)
    move 0 to order-quantity(4)
    move 8.50 to unit-price(4)
    set order-active(4) to true

    move 1005 to order-id(5)
    move "Sample Customer E" to customer-name(5)
    move "Monitor Stand" to product-name(5)
    move 4 to order-quantity(5)
    move 75.00 to unit-price(5)
    set order-active(5) to true.

print-header.
    display separator-line
    display "CUSTOMER ORDER PROCESSING REPORT"
    display "Sample rules: 10% discount from 500, tax 8%"
    display separator-line.

process-order.
    evaluate true
        when order-cancelled(order-index)
            add 1 to cancelled-count
            display "Order " order-id(order-index) " cancelled"
            display separator-line
        when not order-active(order-index)
            add 1 to rejected-count
            display "Order " order-id(order-index)
                " rejected: invalid status"
            display separator-line
        when order-quantity(order-index) = 0
            add 1 to rejected-count
            display "Order " order-id(order-index)
                " rejected: quantity must be positive"
            display separator-line
        when unit-price(order-index) = 0
            add 1 to rejected-count
            display "Order " order-id(order-index)
                " rejected: price must be positive"
            display separator-line
        when other
            perform calculate-order
            perform update-totals
            perform print-order
    end-evaluate.

calculate-order.
    compute subtotal =
        order-quantity(order-index) * unit-price(order-index)
    move zero to discount-amount
    if subtotal >= discount-threshold
        compute discount-amount rounded = subtotal * discount-rate
    end-if
    compute taxable-amount = subtotal - discount-amount
    compute tax-amount rounded = taxable-amount * tax-rate
    compute order-total = taxable-amount + tax-amount.

update-totals.
    add 1 to processed-count
    add subtotal to total-subtotal
    add discount-amount to total-discount
    add tax-amount to total-tax
    add order-total to total-sales.

print-order.
    display "Order:    " order-id(order-index)
    display "Customer: " function trim(customer-name(order-index))
    display "Product:  " function trim(product-name(order-index))
    display "Quantity: " order-quantity(order-index)
    move unit-price(order-index) to formatted-amount
    display "Unit price: " function trim(formatted-amount)
    move subtotal to formatted-amount
    display "Subtotal:   " function trim(formatted-amount)
    move discount-amount to formatted-amount
    display "Discount:   " function trim(formatted-amount)
    move tax-amount to formatted-amount
    display "Tax:        " function trim(formatted-amount)
    move order-total to formatted-amount
    display "Order total:" function trim(formatted-amount)
    display separator-line.

print-summary.
    display "ORDER SUMMARY"
    display "Processed: " processed-count
    display "Cancelled: " cancelled-count
    display "Rejected:  " rejected-count
    move total-subtotal to formatted-amount
    display "Subtotal:  " function trim(formatted-amount)
    move total-discount to formatted-amount
    display "Discount:  " function trim(formatted-amount)
    move total-tax to formatted-amount
    display "Tax:       " function trim(formatted-amount)
    move total-sales to formatted-amount
    display "Total sales: " function trim(formatted-amount)
    display separator-line.

end program OrderProcessing.
