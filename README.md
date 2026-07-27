
I... I don't feel so good.

I barely remember anything. Did Ian dance on the table with a carrot in his mouth? Was Alex singing karaoke with Santa 
Claus? Umberto was _definitely_ handing out Silverbullet-branded gifts to strangers.

I _think_ we might have overdone it at the company Christmas party.

Still though, we should be fine. Let me grab some water, and then we can get to work adding all of the expenses from 
last night into the finance system.

...what do you mean the finance system is gone?... Tim traded it for mince pies and warm milk?... Oh no...

---

We need to rebuild the "(S)ilverbullet (Ex)penses and (I)voices" system, or SExI for short. SExI uses the 
[Trino](https://trino.io/docs/current/index.html) engine, a distributed SQL engine for big data querying.

While Andrea chases those dastardly reindeer down to recover our production server, we'll make do with an in-memory 
database for now, and upload all of our SQL code a fork of this repo. Once we've got our hardware back, we can run these 
sql files against the real database and pretend nothing bad ever happened!

Let's get the repo forked and Trino installed. We can download a shiny new copy of the db engine from docker. 

1. Fork this github repo.
2. Download and install docker desktop. Instructions can be found [here](https://www.docker.com/products/docker-desktop/).
3. Start the SExI container, by running `docker run --name=sexi-silverbullet -p 8080:8080 -d trinodb/trino` at a 
terminal. This publishes trino on `localhost:8080`, so you can connect to it from your own code later on. (If port 8080 
is already taken on your machine, use something like `-p 8081:8080` instead.)
4. You can reset the database at any time by running `docker restart sexi-silverbullet` at a terminal
5. You can access a trino SQL shell using `docker exec -it sexi-silverbullet trino`. Here you can run any SQL commands 
you like, as long as they're supported by trino.
When interacting with trino, `USE` the `memory.default` catalogue.schema.

#

Okay, good start. We have the database server. Now we need to add some data.

Let's start by adding all of the employees to the SExI database, in an `EMPLOYEE` table. 

1. Create an `EMPLOYEE` table using the data in the `hr/employee_index.csv` file. Add all of the data as it appears 
in the file to the table.
2. Set the `exployee_id` and `manager_id` columns to the `TINYINT` data type.
5. Add all of the SQL queries you wrote for this task into the `create_employees.sql` file. Make sure the file is a 
valid SQL file. 

#

Nice one, that feels better already. Next we need to add the receipts we've got last night into an expenses table. As 
more and more of the team wake up from their ~~hangovers~~ slumber and submit their expenses, we'll need to add more 
data to this table.

1. Create a SExI `EXPENSE` table with the following columns:
    - `employee_id TINYINT`
    - `unit_price DECIMAL(8, 2)`
    - `quantity TINYINT`
2. Add the data from the `finance/receipts_from_last_night` directory into the table.
3. Add all of the SQL queries you wrote for this task into the `create_expenses.sql` file. Make sure the file is a 
valid SQL file. 

# 

I guess you know what we need to do next; the suppliers. Thankfully, they've all been very diligent, and submitted 
their invoices promptly. I sure hope we didn't spend too much on all of that extravagant entertainment last night; the 
vodka ice luge was spectacular though...

1. Create a SExI `INVOICE` table with the following columns:
    - `supplier_id TINYINT`
    - `invoice_ammount DECIMAL(8, 2)`
    - `due_date DATE`
2. Create a SExI `SUPPLIER` table with the following columns:
    - `supplier_id TINYINT`
    - `name VARCHAR`
3. Add the data from the `finance/invoices_due` directory into the `INVOICE` table. 
    - The data doesn't have supplier ids, only the company names. Create a supplier_id for each supplier sorted 
    alphabetically.
    - we always pay invoices on the last day of the month. Each `due_date` should be the last day of any given month.
4. Add all of the SQL queries you wrote for this task into the `create_invoices.sql` file. Make sure the file is a 
valid SQL file. 

#

This is great! We're almost done! While you were creating the tables, our HR team reached out to me to make sure that 
everyone in the company has a manager that can approve their expenses.

1. Create a SQL query to check for cycles of employees who approve each others expenses in SExI. The results should contain a 2 columns, one of the employee_id 
in the loop, and then a column representing the loop itself (array or comma separated employee_ids, for example. You choose.) 
2. Add all of the SQL queries you wrote for this task into the `find_manager_cycles.sql` file. Make sure the file is a 
valid SQL file. 

# 

Uh oh! The Chief of Staff has reached out, and they are _angry_! Apparently, some employees have expensed a _lot_ more 
than is outlined in the company handbook, and they want to know who's responsible!

1. Create a SQL query to report the `employee_id`, `employee_name`, `manager_id`, `manager_name` and 
`total_expensed_amount` for anybody who's expensed more than 1000 of goods or services in SExI. Order the offenders by the 
`total_expensed_amount` in descending order.
    - the `expensed_amount` of an `EXPENSE` is the `EXPENSE.unit_price * EXPENSE.quantity`.
    - the `total_expensed_amount` of an `EMPLOYEE` is the `SUM` of the `expensed_amount`s for all `EXPENSE`s with their 
    `employee_id`.
    - the `employee_name` is the `EMPLOYEE.first_name` and `EMPLOYEE.last_name` separated by a space (`" "`) of the 
    employee having the `employee_id`.
    - the `manager_name`is the `EMPLOYEE.first_name` and `EMPLOYEE.last_name` separated by a space (`" "`) of the 
    `EMPLOYEE` having `EMPLOYEE.employee_id = manager_id`.
2. Add all of the SQL queries you wrote for this task into the `calculate_largest_expensors.sql` file. Make sure the 
file is a valid SQL file. 

# 

Phew, i'm glad we've got that all figured out. Finance rang while you were working out the expenses and asked for a 
favour. Apparently they had a little too much brandy sauce with dessert last night, and, well, they can't seem to login 
to their computers, too much fondant in the keyboard. They've asked us to come up with a monthly payment plan for our 
invoices.

This probably feels really confusing. But i'm pretty good with a pen and paper, so i've jotted down our catering 
payment plan so you can check your work:
```
 SUPPLIER_ID |     SUPPLIER_NAME     | PAYMENT_AMOUNT | BALANCE_OUTSTANDING | PAYMENT_DATE
-------------+-----------------------+----------------+---------------------+--------------
           1 | Catering Plus         |        1500.00 |             2000.00 | End of this month
           1 | Catering Plus         |        1500.00 |              500.00 | End of next month
           1 | Catering Plus         |         500.00 |                0.00 | End of the month after
```

1. Create a SQL query to report the `supplier_id`, `supplier_name`, `payment_amount`, `balance_outstanding`, 
`payment_date` for each of our suppliers/invoices in SExI.
    - `supplier_name` is the `SUPPLIER.name` of the `SUPPLIER.supplier_id`.
    - `payment_amount` should be the sum of all appropriate uniform monthly payments to fully pay the `SUPPLIER` for 
    any `INVOICE` 
    before the `INVOICE.due_date`. If a supplier has multiple invoices, the aggregate monthly payments may be uneven. 
    - `balance_outstanding` is the total balance outstanding across ALL `INVOICE`s for the `SUPPLIER.supplier_id`.
    - `date` should be the last day of the month for any payment for any invoice.
    - `SUPPLIER`s with multiple invoices should receive 1 payment per month. 
    - payments start at the end of this month.
2. Add all of the SQL queries you wrote for this task into the `generate_supplier_payment_plans.sql` file. Make sure 
the file is a valid SQL file. 

#

Hold on. Before we ship any of this, Tim just asked me — with a straight face — how we know it's all correct. And, well. 
He traded the last finance system for mince pies, so I'd rather not repeat that conversation. Let's prove our work.

Don't worry, we don't need to test everything — just pick one thing and do it properly. Let's prove out the expenses 
report, since that's the one the Chief of Staff is going to be reading.

1. Write automated tests in Python that validate your `calculate_largest_expensors.sql` query. Please use `pytest` — 
it's what we use here, and it keeps things consistent for whoever reviews your work.
2. Put your tests in a `tests/` directory, along with a `tests/requirements.txt` and a line or two on how to run them. 
The [`trino`](https://pypi.org/project/trino/) package gives you a client for talking to the database on 
`localhost:8080`.

Just the one query is plenty — we're far more interested in *how* you approach testing than in how much you cover. Some 
things you might think about:
- What counts as correct here? Consider the amounts, the ordering, and who does and doesn't show up in the results.
- How does your test get the database into a known state before it asserts anything? `docker restart 
sexi-silverbullet` resets everything, and your `create_*.sql` files will reload it.
- If something is awkward to test because of the way the SQL is written, say so in your README. That's a useful 
finding, not a failure.

#

Awesome! Finance will be so happy with us! Our tech guys are still rebuilding the production database, so upload your 
code to github and take the rest of the afternoon off to ~~recover~~ relax!

1. Upload all of your code to your forked github repo in a new branch, and create a pull request with your changes into 
the qa_test branch.
2. Share your branch name with your recruiting contact, who will be in touch regarding the results of your test.

---

## Solution notes

### Interpretation of the source material

The implementation keeps the source contract as written, with the following
explicit interpretations:

- `employee_id` is used throughout. The CSV header and every downstream task use
  that spelling, so the single `exployee_id` occurrence is treated as a typo.
- `invoice_ammount` is deliberately preserved because it is the column name in
  the required `INVOICE` schema.
- The cycle report returns one row for each employee who is actually in a
  manager cycle. Each row includes a deterministic loop that starts and ends
  with that employee; employees that merely lead into a cycle are excluded.
- Invoice due dates are calculated relative to Trino's `current_date` at load
  time. They are not frozen to dates from the development machine.
- An invoice due in `N` months is paid in `N` month-end instalments, using
  offsets `0` through `N - 1`. This starts payments at the end of the current
  month and matches the supplied Catering Plus example.
- Receipt and invoice item descriptions are intentionally not loaded because
  the required schemas do not define columns for them.

The same decisions are repeated as focused comments in the SQL files where
they affect behavior.

### Payment rounding

Money is converted to integer cents before an invoice is divided into monthly
instalments. When division leaves a remainder, one extra cent is assigned to
each of the earliest instalments until the remainder is exhausted. For example,
`4000.00` over six payments becomes four payments of `666.67` followed by two
payments of `666.66`. This policy:

- keeps every instalment within one cent of every other instalment;
- is deterministic; and
- reconciles every invoice exactly, without floating-point arithmetic.

Instalments are grouped by supplier and payment month before the running
balance is calculated, ensuring that a supplier receives at most one payment
per month.

### Run the SQL

The validated environment uses Trino `483`, the `memory.default` catalog and
schema, and a UTC Trino session. The container image used for validation was:

```text
trinodb/trino@sha256:db58cc93e593a2706553745f276bb119c9810e69918be56ecde088ba7ccb0534
```

From a WSL shell in the repository root, start Trino as described above, wait
until it is ready, then run:

```sh
docker exec -i sexi-silverbullet trino \
  --catalog memory --schema default --timezone UTC < create_employees.sql

docker exec -i sexi-silverbullet trino \
  --catalog memory --schema default --timezone UTC < create_expenses.sql

docker exec -i sexi-silverbullet trino \
  --catalog memory --schema default --timezone UTC < create_invoices.sql

docker exec -i sexi-silverbullet trino \
  --catalog memory --schema default --timezone UTC < find_manager_cycles.sql

docker exec -i sexi-silverbullet trino \
  --catalog memory --schema default --timezone UTC < calculate_largest_expensors.sql

docker exec -i sexi-silverbullet trino \
  --catalog memory --schema default --timezone UTC < generate_supplier_payment_plans.sql
```

The loaders are rerunnable: each drops and recreates only the tables it owns.
No command uses `--ignore-errors`, so a SQL failure produces a nonzero exit.

### Expected baseline results

- `EMPLOYEE`: 9 rows.
- `EXPENSE`: 7 rows totaling `2412.00`.
- `SUPPLIER`: 5 rows.
- `INVOICE`: 6 rows totaling `20000.00`.
- Manager cycle members: employee IDs `1`, `2`, and `4`.
- Largest-expensors report: Alex Jacobson, managed by Umberto Torrielli, with
  `1682.00`.
- Catering Plus payments: `1500.00`, `1500.00`, and `500.00`, with balances
  `2000.00`, `500.00`, and `0.00`.

### Automated tests

The pytest suite executes the submitted SQL files rather than reproducing their
queries in Python. It resets its Trino fixtures before and after each
state-mutating test and checks:

- exact baseline rows, columns, and decimal values;
- aggregation of multiple expenses;
- strict exclusion at exactly `1000.00`;
- inclusion immediately above the threshold;
- descending ordering and deterministic tie-breaking;
- exclusion of employees below the threshold or without expenses;
- loaded table schemas, fixture data, and reference integrity; and
- lightweight cycle-report and payment-plan solution oracles.

See [`tests/README.md`](tests/README.md) for the isolated environment and exact
commands. Tests must run serially because they share Trino's in-memory
`memory.default` schema. Missing files, connection/setup failures, SQL errors,
and assertion failures are intentionally not skipped and produce a nonzero
pytest exit.

### Known limitations

- Invoice dates are intentionally relative to the Trino session date, so
  reloading in a later month produces later due and payment dates.
- The cycle query sets `max_recursion_depth` to five because that is the longest
  non-repeating manager chain in the supplied data. Raise the documented limit
  deliberately if the query is reused with a deeper hierarchy.
- The Memory connector is ephemeral. Restarting the container clears the data,
  and the loader files must be rerun.
- The test suite is deliberately serial because parallel tests would contend
  for the same in-memory tables.
