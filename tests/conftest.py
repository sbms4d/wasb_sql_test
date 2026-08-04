"""Shared fixtures and helpers for the SExI test suite."""

import pathlib
import re

import trino
import pytest

REPO = pathlib.Path(__file__).parent.parent


# ---------------------------------------------------------------------------
# Fixtures
# ---------------------------------------------------------------------------

@pytest.fixture(scope="session")
def trino_conn():
    """Open a single Trino connection for the test session.

    Requires the SExI Trino container running with port 8080 mapped to the host.
    Fails with a connection error if the container is not reachable.
    """
    conn = trino.dbapi.connect(
        host="localhost",
        port=8080,
        user="pytest",
        catalog="memory",
        schema="default",
    )
    yield conn
    conn.close()


@pytest.fixture
def cursor(trino_conn):
    """Return a fresh DB-API cursor for one test."""
    cur = trino_conn.cursor()
    yield cur
    cur.close()


# ---------------------------------------------------------------------------
# Shared helpers
# ---------------------------------------------------------------------------

def run_sql_file(cursor, path: pathlib.Path) -> None:
    """Execute every statement in a SQL file."""
    for stmt in path.read_text().split(";"):
        # Splitting on ";" can leave trailing fragments that are pure comments;
        # strip line comments before deciding whether the segment is executable.
        if re.sub(r"--[^\n]*", "", stmt).strip():
            cursor.execute(stmt.strip())


def load_employees(cursor, rows: list[tuple]) -> None:
    """Drop, create, and populate EMPLOYEE with the given rows.

    Args:
        rows: Tuples of (employee_id, first_name, last_name, job_title, manager_id).
              manager_id may be None.
    """
    cursor.execute("DROP TABLE IF EXISTS memory.default.employee")
    cursor.execute("""
        CREATE TABLE memory.default.employee (
            employee_id  TINYINT,
            first_name   VARCHAR,
            last_name    VARCHAR,
            job_title    VARCHAR,
            manager_id   TINYINT
        )
    """)
    if rows:
        value_literals = []
        for emp_id, first, last, title, mgr_id in rows:
            mgr = "NULL" if mgr_id is None else str(int(mgr_id))
            value_literals.append(
                f"({int(emp_id)}, '{first}', '{last}', '{title}', {mgr})"
            )
        cursor.execute(
            "INSERT INTO memory.default.employee "
            "(employee_id, first_name, last_name, job_title, manager_id) VALUES "
            + ", ".join(value_literals)
        )


def column_names(cursor) -> list[str]:
    """Return column names from the last executed query."""
    return [d[0] for d in cursor.description]
