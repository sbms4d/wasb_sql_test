"""
Tests for calculate_largest_expensors.sql.

The tests control the EMPLOYEE and EXPENSE tables, execute the SQL file
from the repository, and validate the result contract.
"""

import pathlib
from decimal import Decimal

from conftest import REPO, run_sql_file, load_employees, column_names

SQL_FILE = REPO / "calculate_largest_expensors.sql"


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def load_expenses(cursor, rows: list[tuple]) -> None:
    """Drop, create, and populate EXPENSE with the given rows.

    Args:
        rows: Tuples of (employee_id, unit_price, quantity).
              unit_price may be a string like '6.50' or a Decimal.
    """
    cursor.execute("DROP TABLE IF EXISTS memory.default.expense")
    cursor.execute("""
        CREATE TABLE memory.default.expense (
            employee_id  TINYINT,
            unit_price   DECIMAL(8, 2),
            quantity     TINYINT
        )
    """)
    if rows:
        value_literals = []
        for emp_id, unit_price, qty in rows:
            value_literals.append(
                f"({int(emp_id)}, DECIMAL '{unit_price}', {int(qty)})"
            )
        cursor.execute(
            "INSERT INTO memory.default.expense "
            "(employee_id, unit_price, quantity) VALUES "
            + ", ".join(value_literals)
        )


def run_query(cursor) -> list[tuple]:
    """Execute calculate_largest_expensors.sql and return all rows.

    The Trino Python client does not accept a trailing semicolon, so it is
    stripped before execution. The SQL file retains its semicolon for correct
    CLI behaviour.
    """
    cursor.execute(SQL_FILE.read_text().rstrip().rstrip(";"))
    return cursor.fetchall()


# ---------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------

def test_column_contract(cursor):
    """Result must have exactly the five required columns in correct order."""
    load_employees(cursor, [(1, "A", "B", "CEO", None), (2, "C", "D", "Staff", 1)])
    load_expenses(cursor, [(1, "1001.00", 1)])
    run_query(cursor)
    assert column_names(cursor) == [
        "employee_id",
        "employee_name",
        "manager_id",
        "manager_name",
        "total_expensed_amount",
    ]


def test_single_expense_above_threshold(cursor):
    """One expense whose line total exceeds 1000 produces exactly one result row."""
    load_employees(cursor, [
        (1, "Jane", "Doe",   "CEO", 2),
        (2, "Bob",  "Smith", "CFO", None),
    ])
    load_expenses(cursor, [(1, "1001.00", 1)])
    rows = run_query(cursor)
    assert len(rows) == 1
    assert rows[0][0] == 1
    assert rows[0][4] == Decimal("1001.00")


def test_multiple_expenses_aggregate_above_threshold(cursor):
    """Multiple expenses for one employee aggregate correctly above the threshold."""
    load_employees(cursor, [
        (1, "Jane", "Doe", "Staff", 2),
        (2, "Boss", "Man", "CEO",   None),
    ])
    load_expenses(cursor, [
        (1, "400.00", 1),
        (1, "400.00", 1),
        (1, "201.00", 1),  # total = 1001.00
    ])
    rows = run_query(cursor)
    assert len(rows) == 1
    assert rows[0][4] == Decimal("1001.00")


def test_exactly_1000_is_excluded(cursor):
    """An employee with total exactly 1000.00 must not appear (strict > threshold)."""
    load_employees(cursor, [(1, "Edge", "Case", "Staff", None)])
    load_expenses(cursor, [(1, "500.00", 2)])  # 500 * 2 = 1000.00
    rows = run_query(cursor)
    assert rows == []


def test_below_threshold_is_excluded(cursor):
    """An employee below 1000.00 is excluded."""
    load_employees(cursor, [(1, "Low", "Spend", "Staff", None)])
    load_expenses(cursor, [(1, "100.00", 5)])  # 500.00
    rows = run_query(cursor)
    assert rows == []


def test_no_expenses_employee_excluded(cursor):
    """An employee with no expense rows does not appear in the result."""
    load_employees(cursor, [
        (1, "No",   "Expenses", "Staff", None),
        (2, "High", "Spender",  "Staff", None),
    ])
    load_expenses(cursor, [(2, "2000.00", 1)])
    rows = run_query(cursor)
    assert len(rows) == 1
    assert rows[0][0] == 2


def test_descending_order_two_qualifiers(cursor):
    """When two employees qualify, the higher total comes first."""
    load_employees(cursor, [
        (1, "High", "Spender", "Staff", 3),
        (2, "Mid",  "Spender", "Staff", 3),
        (3, "Boss", "Person",  "CEO",   None),
    ])
    load_expenses(cursor, [
        (1, "2000.00", 1),
        (2, "1500.00", 1),
    ])
    rows = run_query(cursor)
    assert len(rows) == 2
    assert rows[0][0] == 1  # higher total first
    assert rows[1][0] == 2


def test_tie_broken_by_employee_id(cursor):
    """Tied totals are broken by employee_id ascending."""
    load_employees(cursor, [
        (1, "First",  "Tie", "Staff", None),
        (2, "Second", "Tie", "Staff", None),
    ])
    load_expenses(cursor, [
        (1, "1500.00", 1),
        (2, "1500.00", 1),
    ])
    rows = run_query(cursor)
    assert len(rows) == 2
    assert rows[0][0] == 1  # lower employee_id first on tie
    assert rows[1][0] == 2


def test_employee_name_format(cursor):
    """employee_name is first_name + space + last_name."""
    load_employees(cursor, [
        (1, "Alice", "Wonderland", "Staff", 2),
        (2, "Carol", "Manager",    "CEO",   None),
    ])
    load_expenses(cursor, [(1, "1001.00", 1)])
    rows = run_query(cursor)
    assert rows[0][1] == "Alice Wonderland"


def test_manager_name_format(cursor):
    """manager_name is first_name + space + last_name of the manager employee."""
    load_employees(cursor, [
        (1, "Alice", "Worker",  "Staff", 2),
        (2, "Carol", "Manager", "CEO",   None),
    ])
    load_expenses(cursor, [(1, "1001.00", 1)])
    rows = run_query(cursor)
    assert rows[0][2] == 2               # manager_id
    assert rows[0][3] == "Carol Manager"  # manager_name


def test_empty_result_when_none_qualify(cursor):
    """Result is empty when no employee exceeds the threshold."""
    load_employees(cursor, [(1, "Cheap", "Charlie", "Staff", None)])
    load_expenses(cursor, [(1, "10.00", 5)])  # 50.00
    rows = run_query(cursor)
    assert rows == []


def test_monetary_values_are_exact_decimals(cursor):
    """Total expensed amount is an exact Decimal value, not a float approximation.

    3 * 333.34 = 1000.02 in exact decimal arithmetic.
    In IEEE 754 double, 3 * 333.34 ≈ 1000.0199999..., so this catches any
    accidental use of floating-point arithmetic.
    """
    load_employees(cursor, [(1, "Dec", "Test", "Staff", None)])
    load_expenses(cursor, [(1, "333.34", 3)])  # 333.34 * 3 = 1000.02
    rows = run_query(cursor)
    assert len(rows) == 1
    assert rows[0][4] == Decimal("1000.02")


def test_actual_dataset_result(cursor):
    """Smoke test on the full production data set: only Alex Jacobson qualifies."""
    run_sql_file(cursor, REPO / "create_employees.sql")
    run_sql_file(cursor, REPO / "create_expenses.sql")
    rows = run_query(cursor)
    assert len(rows) == 1
    assert rows[0][0] == 3                       # employee_id
    assert rows[0][1] == "Alex Jacobson"
    assert rows[0][2] == 2                       # manager_id
    assert rows[0][3] == "Umberto Torrielli"
    assert rows[0][4] == Decimal("1682.00")
