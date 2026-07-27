from __future__ import annotations

import calendar
from datetime import date
from decimal import Decimal

from trino import dbapi

from conftest import execute_statement


EXPECTED_SCHEMAS = {
    "employee": (
        ("employee_id", "tinyint"),
        ("first_name", "varchar"),
        ("last_name", "varchar"),
        ("job_title", "varchar"),
        ("manager_id", "tinyint"),
    ),
    "expense": (
        ("employee_id", "tinyint"),
        ("unit_price", "decimal(8,2)"),
        ("quantity", "tinyint"),
    ),
    "supplier": (
        ("supplier_id", "tinyint"),
        ("name", "varchar"),
    ),
    "invoice": (
        ("supplier_id", "tinyint"),
        ("invoice_ammount", "decimal(8,2)"),
        ("due_date", "date"),
    ),
}

EXPECTED_EMPLOYEES = (
    (1, "Ian", "James", "CEO", 4),
    (2, "Umberto", "Torrielli", "CSO", 1),
    (3, "Alex", "Jacobson", "MD EMEA", 2),
    (4, "Darren", "Poynton", "CFO", 2),
    (5, "Tim", "Beard", "MD APAC", 2),
    (6, "Gemma", "Dodd", "COS", 1),
    (7, "Lisa", "Platten", "CHR", 6),
    (8, "Stefano", "Camisaca", "GM Activation", 2),
    (9, "Andrea", "Ghibaudi", "MD NAM", 2),
)

EXPECTED_EXPENSES = (
    (2, Decimal("17.50"), 4),
    (3, Decimal("6.50"), 14),
    (3, Decimal("11.00"), 20),
    (3, Decimal("13.00"), 75),
    (3, Decimal("22.00"), 18),
    (4, Decimal("40.00"), 9),
    (9, Decimal("300.00"), 1),
)

EXPECTED_SUPPLIERS = (
    (1, "Catering Plus"),
    (2, "Dave's Discos"),
    (3, "Entertainment tonight"),
    (4, "Ice Ice Baby"),
    (5, "Party Animals"),
)


def _month_end(anchor: date, months_after: int) -> date:
    zero_based_month = anchor.year * 12 + anchor.month - 1 + months_after
    year, month_index = divmod(zero_based_month, 12)
    month = month_index + 1
    return date(year, month, calendar.monthrange(year, month)[1])


def test_loaded_table_schemas_are_exact(all_loaded_data: dbapi.Connection) -> None:
    for table_name, expected_schema in EXPECTED_SCHEMAS.items():
        result = execute_statement(all_loaded_data, f"DESCRIBE {table_name}")
        actual_schema = tuple((row[0], row[1]) for row in result.rows)
        assert actual_schema == expected_schema


def test_loaded_rows_match_source_fixtures_exactly(
    all_loaded_data: dbapi.Connection,
) -> None:
    employees = execute_statement(
        all_loaded_data,
        """
        SELECT employee_id, first_name, last_name, job_title, manager_id
        FROM EMPLOYEE
        ORDER BY employee_id
        """,
    )
    expenses = execute_statement(
        all_loaded_data,
        """
        SELECT employee_id, unit_price, quantity
        FROM EXPENSE
        ORDER BY employee_id, unit_price, quantity
        """,
    )
    suppliers = execute_statement(
        all_loaded_data,
        """
        SELECT supplier_id, name
        FROM SUPPLIER
        ORDER BY supplier_id
        """,
    )
    trino_date = execute_statement(
        all_loaded_data,
        "SELECT current_date",
    ).rows[0][0]
    invoices = execute_statement(
        all_loaded_data,
        """
        SELECT supplier_id, invoice_ammount, due_date
        FROM INVOICE
        ORDER BY supplier_id, invoice_ammount, due_date
        """,
    )
    expense_totals = execute_statement(
        all_loaded_data,
        """
        SELECT
            employee_id,
            SUM(unit_price * CAST(quantity AS DECIMAL(3, 0)))
        FROM EXPENSE
        GROUP BY employee_id
        ORDER BY employee_id
        """,
    )
    invoice_total = execute_statement(
        all_loaded_data,
        "SELECT SUM(invoice_ammount) FROM INVOICE",
    )

    expected_invoices = (
        (1, Decimal("1500.00"), _month_end(trino_date, 3)),
        (1, Decimal("2000.00"), _month_end(trino_date, 2)),
        (2, Decimal("500.00"), _month_end(trino_date, 1)),
        (3, Decimal("6000.00"), _month_end(trino_date, 3)),
        (4, Decimal("4000.00"), _month_end(trino_date, 6)),
        (5, Decimal("6000.00"), _month_end(trino_date, 3)),
    )

    assert employees.rows == EXPECTED_EMPLOYEES
    assert expenses.rows == EXPECTED_EXPENSES
    assert suppliers.rows == EXPECTED_SUPPLIERS
    assert invoices.rows == expected_invoices
    assert expense_totals.rows == (
        (2, Decimal("70.00")),
        (3, Decimal("1682.00")),
        (4, Decimal("360.00")),
        (9, Decimal("300.00")),
    )
    assert sum(row[1] for row in expense_totals.rows) == Decimal("2412.00")
    assert invoice_total.rows == ((Decimal("20000.00"),),)


def test_loaded_data_integrity_constraints(all_loaded_data: dbapi.Connection) -> None:
    result = execute_statement(
        all_loaded_data,
        """
        SELECT
            (SELECT count(*) FROM EMPLOYEE) AS employee_count,
            (SELECT count(DISTINCT employee_id) FROM EMPLOYEE) AS employee_ids,
            (SELECT count(*) FROM EXPENSE) AS expense_count,
            (SELECT count(*) FROM SUPPLIER) AS supplier_count,
            (SELECT count(DISTINCT supplier_id) FROM SUPPLIER) AS supplier_ids,
            (SELECT count(*) FROM INVOICE) AS invoice_count,
            (
                SELECT count(*)
                FROM EMPLOYEE AS employee
                LEFT JOIN EMPLOYEE AS manager
                    ON manager.employee_id = employee.manager_id
                WHERE manager.employee_id IS NULL
            ) AS orphan_managers,
            (
                SELECT count(*)
                FROM EXPENSE
                LEFT JOIN EMPLOYEE
                    ON EMPLOYEE.employee_id = EXPENSE.employee_id
                WHERE EMPLOYEE.employee_id IS NULL
            ) AS orphan_expenses,
            (
                SELECT count(*)
                FROM INVOICE
                LEFT JOIN SUPPLIER
                    ON SUPPLIER.supplier_id = INVOICE.supplier_id
                WHERE SUPPLIER.supplier_id IS NULL
            ) AS orphan_invoices,
            (
                SELECT count(*)
                FROM EXPENSE
                WHERE unit_price <= DECIMAL '0.00' OR quantity <= 0
            ) AS invalid_expenses,
            (
                SELECT count(*)
                FROM INVOICE
                WHERE invoice_ammount <= DECIMAL '0.00'
                   OR due_date <> last_day_of_month(due_date)
            ) AS invalid_invoices
        """,
    )

    assert result.rows == ((9, 9, 7, 5, 5, 6, 0, 0, 0, 0, 0),)
