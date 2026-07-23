from __future__ import annotations

from decimal import Decimal
from pathlib import Path
import subprocess

import pytest
import trino

ROOT = Path(__file__).resolve().parents[1]
SQL_SETUP_FILES = [
    ROOT / "create_employees.sql",
    ROOT / "create_expenses.sql",
    ROOT / "create_invoices.sql",
]
LARGEST_EXPENSORS_SQL = ROOT / "calculate_largest_expensors.sql"


def _split_sql_statements(sql_text: str) -> list[str]:
    return [statement.strip() for statement in sql_text.split(";") if statement.strip()]


def _execute_sql_file(cursor, file_path: Path) -> None:
    sql_text = file_path.read_text(encoding="utf-8")
    for statement in _split_sql_statements(sql_text):
        cursor.execute(statement)


@pytest.fixture(scope="module")
def trino_cursor():
    try:
        subprocess.run(
            ["docker", "restart", "sexi-silverbullet"],
            check=True,
            capture_output=True,
            text=True,
            timeout=20,
        )
    except (subprocess.CalledProcessError, FileNotFoundError, subprocess.TimeoutExpired) as exc:
        pytest.skip(f"Docker container restart failed: {exc}")

    connection = trino.dbapi.connect(
        host="localhost",
        port=8080,
        user="pytest",
        catalog="memory",
        schema="default",
    )
    cursor = connection.cursor()

    for setup_file in SQL_SETUP_FILES:
        _execute_sql_file(cursor, setup_file)

    yield cursor

    cursor.close()
    connection.close()


def test_calculate_largest_expensors_amounts_order_and_population(trino_cursor):
    # Push Darren over the threshold so we can validate ordering across multiple offenders.
    trino_cursor.execute("INSERT INTO expense (employee_id, unit_price, quantity) VALUES (4, 200.00, 6)")

    query = LARGEST_EXPENSORS_SQL.read_text(encoding="utf-8")
    statements = _split_sql_statements(query)

    for statement in statements[:-1]:
        trino_cursor.execute(statement)

    trino_cursor.execute(statements[-1])
    rows = trino_cursor.fetchall()

    assert len(rows) == 2

    expected = {
        3: ("Alex Jacobson", 2, "Umberto Torrielli", Decimal("1682.00")),
        4: ("Darren Poynton", 2, "Umberto Torrielli", Decimal("1560.00")),
    }

    for row in rows:
        employee_id, employee_name, manager_id, manager_name, total = row
        exp_name, exp_manager_id, exp_manager_name, exp_total = expected[employee_id]
        assert employee_name == exp_name
        assert manager_id == exp_manager_id
        assert manager_name == exp_manager_name
        assert Decimal(str(total)) == exp_total

    # Output must be sorted by total desc.
    assert rows[0][0] == 3
    assert rows[1][0] == 4
