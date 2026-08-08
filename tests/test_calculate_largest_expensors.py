from decimal import Decimal
from pathlib import Path

import trino


PROJECT_ROOT = Path(__file__).resolve().parent.parent
SQL_FILE = PROJECT_ROOT / "calculate_largest_expensors.sql"


def get_connection():
    return trino.dbapi.connect(
        host="localhost",
        port=8080,
        user="pytest",
        catalog="memory",
        schema="default",
    )


def test_calculate_largest_expensors():
    query = SQL_FILE.read_text(encoding="utf-8").strip().rstrip(";").strip()

    assert query, "calculate_largest_expensors.sql must not be empty"

    connection = get_connection()
    cursor = connection.cursor()

    cursor.execute(query)
    actual = cursor.fetchall()

    expected = [
        [3, "Alex Jacobson", 2, "Umberto Torrielli", Decimal("1682.00")],
    ]

    assert actual == expected
