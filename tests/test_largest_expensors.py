from __future__ import annotations

from decimal import Decimal

from trino import dbapi

from conftest import execute_file, execute_statement


EXPECTED_COLUMNS = (
    "employee_id",
    "employee_name",
    "manager_id",
    "manager_name",
    "total_expensed_amount",
)


def test_baseline_report_is_exact(employee_expense_data: dbapi.Connection) -> None:
    result = execute_file(employee_expense_data, "largest_expensors")

    assert result.columns == EXPECTED_COLUMNS
    assert result.rows == (
        (3, "Alex Jacobson", 2, "Umberto Torrielli", Decimal("1682.00")),
    )


def test_multiple_expenses_aggregate_and_resolve_manager(
    employee_expense_data: dbapi.Connection,
) -> None:
    execute_statement(
        employee_expense_data,
        """
        INSERT INTO EXPENSE (employee_id, unit_price, quantity)
        VALUES
            (CAST(5 AS TINYINT), DECIMAL '600.00', CAST(1 AS TINYINT)),
            (CAST(5 AS TINYINT), DECIMAL '250.00', CAST(2 AS TINYINT))
        """,
    )

    result = execute_file(employee_expense_data, "largest_expensors")

    assert result.columns == EXPECTED_COLUMNS
    assert result.rows == (
        (3, "Alex Jacobson", 2, "Umberto Torrielli", Decimal("1682.00")),
        (5, "Tim Beard", 2, "Umberto Torrielli", Decimal("1100.00")),
    )


def test_ordering_boundary_ties_and_exclusions(
    employee_expense_data: dbapi.Connection,
) -> None:
    execute_statement(
        employee_expense_data,
        """
        INSERT INTO EXPENSE (employee_id, unit_price, quantity)
        VALUES
            (CAST(1 AS TINYINT), DECIMAL '2000.00', CAST(1 AS TINYINT)),
            (CAST(5 AS TINYINT), DECIMAL '1000.00', CAST(1 AS TINYINT)),
            (CAST(6 AS TINYINT), DECIMAL '1000.01', CAST(1 AS TINYINT)),
            (CAST(7 AS TINYINT), DECIMAL '999.99', CAST(1 AS TINYINT)),
            (CAST(9 AS TINYINT), DECIMAL '700.01', CAST(1 AS TINYINT))
        """,
    )

    result = execute_file(employee_expense_data, "largest_expensors")

    assert result.columns == EXPECTED_COLUMNS
    assert result.rows == (
        (1, "Ian James", 4, "Darren Poynton", Decimal("2000.00")),
        (3, "Alex Jacobson", 2, "Umberto Torrielli", Decimal("1682.00")),
        (6, "Gemma Dodd", 1, "Ian James", Decimal("1000.01")),
        (9, "Andrea Ghibaudi", 2, "Umberto Torrielli", Decimal("1000.01")),
    )

    returned_ids = {row[0] for row in result.rows}
    assert returned_ids.isdisjoint({5, 7, 8})
