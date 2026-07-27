# Integration tests

These tests connect to a running Trino server, reset tables in
`memory.default`, and execute the submitted SQL files from the repository root.
They do not duplicate the analytical SQL in Python.

## Prerequisites

Start the assessment container and wait until Trino accepts queries:

```sh
docker run --name sexi-silverbullet -p 8080:8080 -d trinodb/trino
docker exec sexi-silverbullet trino --execute "SELECT 1"
```

If the named container already exists, start it with
`docker start sexi-silverbullet` instead of creating another one.

## Install and run

From the repository root in WSL Ubuntu:

```sh
python3 -m venv /tmp/wasb-sql-test-venv
source /tmp/wasb-sql-test-venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r tests/requirements.txt
python -m pip check
python -m pytest -q
```

The defaults are `localhost:8080`, user `pytest`, catalog `memory`, schema
`default`, and UTC. Override connection details when needed:

```sh
TRINO_HOST=localhost TRINO_PORT=8081 TRINO_USER=pytest python -m pytest -q
```

Run the required report tests alone with:

```sh
python -m pytest -q tests/test_largest_expensors.py
```

Do not use `pytest-xdist` or `pytest -n`: the tests deliberately share and
reset the in-memory `memory.default` tables. Missing SQL files, connection
failures, setup failures, SQL errors, and assertion failures all produce a
nonzero exit status.
