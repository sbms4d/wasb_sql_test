# SExI Test Suite

This folder contains SQL test scripts used to verify the correctness of the SExI (Silverbullet Expenses and Invoices) system. These tests help validate table schemas, data loading, and business logic (like expense calculations and invoice payment plans) in a clean, repeatable way.

---

## How to Run Tests

You can run any test using Trino via Docker. Example:

```bash

docker exec -i sexi-silverbullet trino < test/test_find_manager_cycles.sql
docker exec -i sexi-silverbullet trino < sql/find_manager_cycles.sql

docker exec -i sexi-silverbullet trino < test/test_calculate_largest_expensor.sql
docker exec -i sexi-silverbullet trino < sql/calculate_largest_expensor.sql

docker exec -i sexi-silverbullet trino < test/test_supplier_payment_plan.sql
docker exec -i sexi-silverbullet trino < sql/generate_supplier_payment_plans.sql
