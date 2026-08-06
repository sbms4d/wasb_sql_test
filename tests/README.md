# Running the expense report tests

Start Trino on `localhost:8080`, then create a virtual environment from the
repository root:

```bash
python3 -m venv .venv
.venv/bin/pip install -r tests/requirements.txt
.venv/bin/pytest -q
```

The tests rebuild `EMPLOYEE` and `EXPENSE` before every case. Do not run them
against a shared Trino memory catalogue.
