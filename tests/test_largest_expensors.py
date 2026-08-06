from decimal import Decimal
from pathlib import Path
from typing import Iterator, cast

import pytest
import trino
from trino.dbapi import Connection, Cursor


ROOT = Path(__file__).resolve().parents[1]
ReportRow = tuple[int, str, int, str, Decimal]
Report = tuple[tuple[str, ...], list[ReportRow]]


def execute_file(cursor: Cursor, filename: str) -> Cursor:
    sql = (ROOT / filename).read_text(encoding="utf-8")
    for statement in sql.rstrip(";\n").split(";"):
        cursor.execute(statement.strip())
    return cursor


@pytest.fixture(scope="session")
def trino_connection() -> Iterator[Connection]:
    connection = trino.dbapi.connect(
        host="localhost",
        port=8080,
        user="sexi_test",
        catalog="memory",
        schema="default",
    )
    yield connection
    connection.close()


@pytest.fixture()
def expense_database(trino_connection: Connection) -> Cursor:
    cursor = trino_connection.cursor()
    execute_file(cursor, "create_employees.sql")
    execute_file(cursor, "create_expenses.sql")
    return cursor


def read_report(cursor: Cursor) -> Report:
    execute_file(cursor, "calculate_largest_expensors.sql")
    rows = cast(list[ReportRow], [tuple(row) for row in cursor.fetchall()])
    columns = tuple(column[0] for column in cursor.description)
    return columns, rows


def test_report_from_source_files(expense_database: Cursor) -> None:
    columns, rows = read_report(expense_database)

    assert columns == (
        "employee_id",
        "employee_name",
        "manager_id",
        "manager_name",
        "total_expensed_amount",
    )
    assert rows == [
        (3, "Alex Jacobson", 2, "Umberto Torrielli", Decimal("1682.00"))
    ]


def test_report_contract(expense_database: Cursor) -> None:
    expense_database.execute(
        """
        INSERT INTO memory.default.expense VALUES
            (CAST(2 AS TINYINT), DECIMAL '1930.00', CAST(1 AS TINYINT)),
            (CAST(5 AS TINYINT), DECIMAL '500.00', CAST(2 AS TINYINT)),
            (CAST(5 AS TINYINT), DECIMAL '111.11', CAST(1 AS TINYINT)),
            (CAST(7 AS TINYINT), DECIMAL '1000.00', CAST(1 AS TINYINT)),
            (CAST(8 AS TINYINT), DECIMAL '1111.11', CAST(1 AS TINYINT))
        """
    )

    _, rows = read_report(expense_database)
    assert rows == [
        (2, "Umberto Torrielli", 1, "Ian James", Decimal("2000.00")),
        (3, "Alex Jacobson", 2, "Umberto Torrielli", Decimal("1682.00")),
        (5, "Tim Beard", 2, "Umberto Torrielli", Decimal("1111.11")),
        (8, "Stefano Camisaca", 2, "Umberto Torrielli", Decimal("1111.11")),
    ]
