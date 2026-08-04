"""
Tests for find_manager_cycles.sql.

The tests control the EMPLOYEE table, execute the SQL file from the repository,
and validate the result contract.
"""

from conftest import REPO, run_sql_file, load_employees, column_names

SQL_FILE = REPO / "find_manager_cycles.sql"


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def run_query(cursor) -> list[tuple]:
    """Execute find_manager_cycles.sql and return all rows."""
    cursor.execute(SQL_FILE.read_text().rstrip().rstrip(";"))
    return cursor.fetchall()


# ---------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------

def test_column_contract(cursor):
    """Result must have exactly the two required columns in correct order."""
    load_employees(cursor, [
        (1, "A", "A", "Staff", 2),
        (2, "B", "B", "Staff", 1),
    ])
    run_query(cursor)
    assert column_names(cursor) == ["employee_id", "cycle"]


def test_no_cycles_returns_empty(cursor):
    """A linear manager chain with no cycle produces an empty result."""
    load_employees(cursor, [
        (1, "Top", "Dog", "CEO",   None),
        (2, "Mid", "Guy", "VP",    1),
        (3, "Low", "Guy", "Staff", 2),
    ])
    rows = run_query(cursor)
    assert rows == []


def test_two_person_cycle(cursor):
    """A <-> B: both members appear, sharing the same cycle string."""
    load_employees(cursor, [
        (1, "Alice", "A", "Staff", 2),
        (2, "Bob",   "B", "Staff", 1),
    ])
    rows = run_query(cursor)
    assert len(rows) == 2
    assert {r[0] for r in rows} == {1, 2}
    assert rows[0][1] == rows[1][1]


def test_cycle_string_format(cursor):
    """Cycle string lists IDs separated by ' -> ', anchored at the minimum member."""
    load_employees(cursor, [
        (1, "A", "A", "Staff", 2),
        (2, "B", "B", "Staff", 1),
    ])
    rows = run_query(cursor)
    assert {r[1] for r in rows} == {"1 -> 2"}


def test_three_person_cycle(cursor):
    """A -> B -> C -> A: all three members reported with the correct cycle string."""
    load_employees(cursor, [
        (1, "A", "A", "Staff", 2),
        (2, "B", "B", "Staff", 3),
        (3, "C", "C", "Staff", 1),
    ])
    rows = run_query(cursor)
    assert len(rows) == 3
    assert {r[0] for r in rows} == {1, 2, 3}
    assert {r[1] for r in rows} == {"1 -> 2 -> 3"}


def test_non_cycle_employees_excluded(cursor):
    """Employees who point into a cycle but are not part of it are excluded."""
    load_employees(cursor, [
        (1, "Cycle",  "A", "Staff", 2),
        (2, "Cycle",  "B", "Staff", 1),
        (3, "Linear", "C", "Staff", 1),   # points into cycle, not in it
        (4, "Root",   "D", "CEO",   None),
    ])
    rows = run_query(cursor)
    assert {r[0] for r in rows} == {1, 2}


def test_results_ordered_by_employee_id(cursor):
    """Rows are returned in ascending employee_id order."""
    load_employees(cursor, [
        (3, "C", "C", "Staff", 1),
        (1, "A", "A", "Staff", 2),
        (2, "B", "B", "Staff", 3),
    ])
    rows = run_query(cursor)
    ids = [r[0] for r in rows]
    assert ids == sorted(ids)


def test_actual_dataset_result(cursor):
    """Production employees contain exactly one cycle: Ian(1) – Darren(4) – Umberto(2)."""
    run_sql_file(cursor, REPO / "create_employees.sql")
    rows = run_query(cursor)
    assert len(rows) == 3
    assert {r[0] for r in rows} == {1, 2, 4}
    assert {r[1] for r in rows} == {"1 -> 4 -> 2"}
