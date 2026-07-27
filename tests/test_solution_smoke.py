from __future__ import annotations

import calendar
from collections import defaultdict
from decimal import Decimal

from trino import dbapi

from conftest import execute_file


def test_manager_cycles_report_only_real_cycle_members(
    all_loaded_data: dbapi.Connection,
) -> None:
    result = execute_file(all_loaded_data, "manager_cycles")

    assert len(result.columns) == 2
    assert tuple(row[0] for row in result.rows) == (1, 2, 4)

    manager_by_employee = {1: 4, 2: 1, 3: 2, 4: 2, 5: 2, 6: 1, 7: 6, 8: 2, 9: 2}
    for employee_id, raw_loop in result.rows:
        loop = tuple(raw_loop)
        assert loop[0] == employee_id
        assert loop[-1] == employee_id
        assert len(loop) == len(set(loop[:-1])) + 1
        assert all(
            manager_by_employee[current] == following
            for current, following in zip(loop, loop[1:])
        )


def test_payment_plan_matches_oracle_and_finishes_at_zero(
    all_loaded_data: dbapi.Connection,
) -> None:
    result = execute_file(all_loaded_data, "payment_plans")

    assert result.columns == (
        "supplier_id",
        "supplier_name",
        "payment_amount",
        "balance_outstanding",
        "payment_date",
    )
    assert len(result.rows) == 16

    rows_by_supplier: dict[int, list[tuple[object, ...]]] = defaultdict(list)
    supplier_months: set[tuple[int, object]] = set()
    for row in result.rows:
        supplier_id, _, _, _, payment_date = row
        supplier_month = (supplier_id, payment_date)
        assert supplier_month not in supplier_months
        supplier_months.add(supplier_month)
        last_day = calendar.monthrange(payment_date.year, payment_date.month)[1]
        assert payment_date == payment_date.replace(day=last_day)
        rows_by_supplier[supplier_id].append(row)

    catering_rows = rows_by_supplier[1]
    assert [row[1] for row in catering_rows] == ["Catering Plus"] * 3
    assert [row[2] for row in catering_rows] == [
        Decimal("1500.00"),
        Decimal("1500.00"),
        Decimal("500.00"),
    ]
    assert [row[3] for row in catering_rows] == [
        Decimal("2000.00"),
        Decimal("500.00"),
        Decimal("0.00"),
    ]

    assert set(rows_by_supplier) == {1, 2, 3, 4, 5}
    assert all(rows[-1][3] == Decimal("0.00") for rows in rows_by_supplier.values())
