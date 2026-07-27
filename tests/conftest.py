from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

import pytest
import sqlparse
from sqlparse import tokens
from trino import dbapi


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]
SQL_FILES = {
    "employees": REPOSITORY_ROOT / "create_employees.sql",
    "expenses": REPOSITORY_ROOT / "create_expenses.sql",
    "invoices": REPOSITORY_ROOT / "create_invoices.sql",
    "manager_cycles": REPOSITORY_ROOT / "find_manager_cycles.sql",
    "largest_expensors": REPOSITORY_ROOT / "calculate_largest_expensors.sql",
    "payment_plans": REPOSITORY_ROOT / "generate_supplier_payment_plans.sql",
}


@dataclass(frozen=True)
class SqlResult:
    columns: tuple[str, ...]
    rows: tuple[tuple[object, ...], ...]


def pytest_configure(config: pytest.Config) -> None:
    """Reject parallel execution before shared Memory-catalog state is changed."""
    worker_count = getattr(config.option, "numprocesses", 0)
    if worker_count not in (None, 0, "0"):
        raise pytest.UsageError(
            "These integration tests share memory.default and must run without pytest-xdist."
        )


def _contains_executable_sql(statement: str) -> bool:
    parsed = sqlparse.parse(statement)
    if not parsed:
        return False

    return any(
        not token.is_whitespace and token.ttype not in tokens.Comment
        for token in parsed[0].flatten()
    )


def execute_sql(cursor: dbapi.Cursor, sql: str) -> SqlResult:
    """Execute every statement and return the final statement's complete result."""
    statements = [
        statement
        for statement in sqlparse.split(sql, strip_semicolon=True)
        if _contains_executable_sql(statement)
    ]
    if not statements:
        raise AssertionError("SQL text contains no executable statements")

    final_result = SqlResult(columns=(), rows=())
    for statement in statements:
        cursor.execute(statement)
        rows = tuple(tuple(row) for row in cursor.fetchall())
        description = cursor.description
        if description is None:
            final_result = SqlResult(columns=(), rows=rows)
            continue

        final_result = SqlResult(
            columns=tuple(column[0] for column in description),
            rows=rows,
        )

    return final_result


def execute_sql_file(cursor: dbapi.Cursor, path: Path) -> SqlResult:
    if not path.is_file():
        raise AssertionError(f"Required SQL file is missing: {path}")

    sql = path.read_text(encoding="utf-8")
    if not sql.strip():
        raise AssertionError(f"Required SQL file is empty: {path}")

    return execute_sql(cursor, sql)


def execute_statement(connection: dbapi.Connection, sql: str) -> SqlResult:
    cursor = connection.cursor()
    try:
        return execute_sql(cursor, sql)
    finally:
        cursor.close()


def execute_file(connection: dbapi.Connection, key: str) -> SqlResult:
    cursor = connection.cursor()
    try:
        return execute_sql_file(cursor, SQL_FILES[key])
    finally:
        cursor.close()


def reset_employee_expense_data(connection: dbapi.Connection) -> None:
    execute_file(connection, "employees")
    execute_file(connection, "expenses")


def reset_all_data(connection: dbapi.Connection) -> None:
    reset_employee_expense_data(connection)
    execute_file(connection, "invoices")


@pytest.fixture(scope="session", autouse=True)
def required_sql_files() -> Iterable[None]:
    problems = [
        str(path)
        for path in SQL_FILES.values()
        if not path.is_file() or not path.read_text(encoding="utf-8").strip()
    ]
    if problems:
        pytest.fail(
            "Required SQL files must exist and contain executable SQL:\n"
            + "\n".join(problems)
        )
    yield


@pytest.fixture(scope="session")
def trino_connection() -> Iterable[dbapi.Connection]:
    host = os.getenv("TRINO_HOST", "localhost")
    raw_port = os.getenv("TRINO_PORT", "8080")
    user = os.getenv("TRINO_USER", "pytest")

    try:
        port = int(raw_port)
    except ValueError:
        pytest.fail(f"TRINO_PORT must be an integer, got {raw_port!r}")

    try:
        connection = dbapi.connect(
            host=host,
            port=port,
            user=user,
            catalog="memory",
            schema="default",
            timezone="UTC",
        )
        context = execute_statement(
            connection,
            "SELECT current_catalog, current_schema, current_timezone()",
        )
    except Exception as exc:
        pytest.fail(
            f"Could not query Trino at {host}:{port}; ensure the container is ready: {exc}"
        )

    try:
        assert context.rows == (("memory", "default", "UTC"),)
        yield connection
    finally:
        connection.close()


@pytest.fixture
def employee_expense_data(
    request: pytest.FixtureRequest,
    trino_connection: dbapi.Connection,
) -> dbapi.Connection:
    request.addfinalizer(lambda: reset_employee_expense_data(trino_connection))
    reset_employee_expense_data(trino_connection)
    return trino_connection


@pytest.fixture
def all_loaded_data(
    request: pytest.FixtureRequest,
    trino_connection: dbapi.Connection,
) -> dbapi.Connection:
    request.addfinalizer(lambda: reset_all_data(trino_connection))
    reset_all_data(trino_connection)
    return trino_connection
