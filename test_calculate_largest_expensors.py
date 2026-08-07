from decimal import Decimal

def test_alex_expense_total():
expenses = [
(6.50, 14),
(11.00, 20),
(22.00, 18),
(13.00, 75)
]

total = sum(price * quantity for price, quantity in expenses)

assert Decimal(str(total)) == Decimal("1682.0")