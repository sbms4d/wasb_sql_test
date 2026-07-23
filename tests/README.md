Install test dependencies:

pip install -r tests/requirements.txt

Run the tests:

python -m pytest -q tests

Or use the built-in package entry point:

python -m tests

Notes:

The SQL files in this repo can contain multiple statements (for example, `USE` plus a final `SELECT`).
The test suite executes each statement in order so query files remain runnable in Trino and testable in Python.
