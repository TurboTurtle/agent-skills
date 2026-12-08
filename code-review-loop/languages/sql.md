# Language file: SQL

## Identity

- **id:** `sql`
- **File version:** 1.0 (2026-11-30)
- **Names:** SQL, across PostgreSQL, SQLite, MySQL, and MariaDB. Always take
  the target dialect from the project; assume standard ANSI SQL only where no
  dialect is stated.
- **Recognized by:**
  - files: `*.sql`, `*.ddl`, `*.dml`, `*.psql`, `*.mysql`, `*.sqlite`;
  - migration and schema layouts: `migrations/`, `alembic/`, `flyway/`,
    `liquibase/`, `prisma/migrations/`, `db/migrate/`, `schema.sql`,
    `init.sql`, `sqlc.yaml`, `sqlc.json`, `.sqlfluff`, `.squawk.toml`;
  - embedded SQL inside host languages: Python (`sqlite3`, `psycopg`,
    `asyncpg`, SQLAlchemy `text()`), Kotlin/Java (JDBC, Room `@Query`,
    Exposed `exec()`), Bash (`psql -c`, `sqlite3`, `mysql -e`), and ORM raw
    queries or migrations.
- **Embedded languages to hand to their own files, if present:** regular
  expressions (`~`, `REGEXP`, `REGEXP_LIKE`), procedural bodies (PL/pgSQL),
  and JSONPath expressions.

## Versions

### Finding a project's supported range

A SQL project has a **dialect** and an **engine version range**. Take both
from the project, in this order, and report any disagreement between the
sources (minor):

1. an explicit statement in the contributor guide, README, or agent
   instructions;
2. container/deployment definitions (`Containerfile`, `Dockerfile`, Quadlets,
   compose files, CI service images such as `postgres:16` or `mysql:8.4`, IaC
   engine versions);
3. SQL linter or code-generator configs (`.sqlfluff`, `sqlc.yaml`,
   `.squawk.toml`) and migration tool configs (`alembic.ini`, Flyway,
   Liquibase, Prisma);
4. for embedded SQLite: the SQLite version bundled with the oldest supported
   OS, Python (`sqlite3.sqlite_version`), or Android `minSdk` API level.

### What needs which version

#### PostgreSQL

| Version | Needs at least this version | Behavior changes, deprecations, removals |
|---|---|---|
| 12 | stored generated columns (`GENERATED ALWAYS AS ... STORED`) | CTEs are no longer automatic optimization fences unless `MATERIALIZED` is written |
| 13 | `gen_random_uuid()` built in (no `pgcrypto` needed); `FETCH FIRST ... WITH TIES` | |
| 14 | multiranges; `SEARCH` and `CYCLE` clauses on recursive CTEs; `date_bin()` | |
| 15 | `MERGE`; `UNIQUE NULLS NOT DISTINCT` | `CREATE` privilege on the `public` schema revoked from `PUBLIC` by default |
| 16 | `SQL/JSON` constructors and `IS JSON` predicates; `ANY_VALUE()` | |
| 17 | `JSON_TABLE()`; `MERGE ... RETURNING`; `COPY ... ON_ERROR ignore` | |
| 18 | `uuidv7()`; virtual generated columns (`GENERATED ALWAYS AS ... VIRTUAL`, default); `RETURNING OLD`/`NEW` in DML | |

#### SQLite

| Version | Needs at least this version | Behavior changes, deprecations, removals |
|---|---|---|
| 3.24 | `INSERT ... ON CONFLICT` (`UPSERT`) | |
| 3.25 | window functions (`OVER (...)`) | |
| 3.31 | generated columns (`GENERATED ALWAYS AS`) | |
| 3.35 | `RETURNING` on `INSERT`/`UPDATE`/`DELETE`; `ALTER TABLE DROP COLUMN`; `MATERIALIZED` CTE hint | |
| 3.37 | `STRICT` tables (enforces declared column types) | |
| 3.38 | `->` and `->>` JSON operators built in (JSON1 enabled by default) | |
| 3.39 | `RIGHT JOIN` and `FULL OUTER JOIN` | |

#### MySQL and MariaDB

| Version | Needs at least this version | Behavior changes, deprecations, removals |
|---|---|---|
| MySQL 8.0 | CTEs (`WITH`), window functions, `NOWAIT`/`SKIP LOCKED`, `JSON_TABLE()`, enforced `CHECK` constraints (8.0.16+) | default charset becomes `utf8mb4`; `CHECK` constraints were parsed and silently ignored before 8.0.16 |
| MySQL 8.4 | LTS release | `mysql_native_password` disabled by default; legacy deprecated flags removed |
| MariaDB 10.5 | `INSERT ... RETURNING`, `DELETE ... RETURNING` | MySQL does **not** support `RETURNING` |

### Platform and implementation differences that matter

- **String concatenation and quoting:** `||` concatenates strings in ANSI SQL,
  PostgreSQL, and SQLite, but is logical `OR` in MySQL unless
  `PIPES_AS_CONCAT` SQL mode is set. Double quotes (`"`) quote identifiers in
  PostgreSQL and SQLite, while MySQL defaults to backticks (`` ` ``). In
  SQLite, unless double-quoted strings in DML are disabled, an unknown
  `"col_name"` silently becomes a string literal instead of an error.
- **SQLite foreign keys are OFF by default:** `FOREIGN KEY` clauses are parsed
  and silently ignored unless `PRAGMA foreign_keys = ON` is run on **every**
  connection. See SQL-H11.
- **SQLite type affinity:** without `STRICT` (3.37+), SQLite stores arbitrary
  text inside `INTEGER` or `NUMERIC` columns without error. See SQL-H11.
- **Implicit DDL commits:** MySQL and MariaDB implicitly commit the active
  transaction before and after DDL (`ALTER TABLE`, `CREATE TABLE`, `DROP`), so
  a failing multi-statement migration cannot be rolled back atomically;
  PostgreSQL and SQLite support transactional DDL.
- **MySQL `utf8` is 3-byte `utf8mb3`:** it rejects or truncates 4-byte UTF-8
  characters (emoji, supplementary CJK). Always use `utf8mb4`. See SQL-H18.
- **Identifier case folding:** PostgreSQL folds unquoted identifiers to
  lowercase; MySQL table names are case-sensitive on Linux filesystems
  (`lower_case_table_names=0`) and case-insensitive on macOS/Windows.
- **Empty `IN ()`:** SQLite accepts `WHERE id IN ()` as false, while
  PostgreSQL, MySQL, and ANSI SQL reject it as a syntax error. See SQL-H19.

## Tools

Run each in check-only mode, at the project's configuration, and only if the
project configures it. Never run a formatter in write mode, and never connect
to production, staging, or shared databases.

| Tool | Check-only command | Configuration found in |
|---|---|---|
| SQLFluff | `sqlfluff lint --dialect <dialect> FILES` | `.sqlfluff`, `setup.cfg`, `pyproject.toml` `[tool.sqlfluff]` |
| Squawk (PostgreSQL migrations) | `squawk FILES` | `.squawk.toml`, CLI flags in CI |
| sqlc | `sqlc compile` / `sqlc vet` | `sqlc.yaml`, `sqlc.json` |
| sqlfmt | `sqlfmt --check --diff FILES` | `pyproject.toml` `[tool.sqlfmt]` |

Also look in `.pre-commit-config.yaml` and CI workflow files for dialect flags
and exact commands.

Engine checks that need no extra tool (scratch/in-memory only):

- **SQLite syntax and behavioral probes:** `sqlite3 :memory: < probe.sql` (or
  `python3 -c 'import sqlite3, sys; ...'` when the `sqlite3` CLI is absent).
- **Query plans without side effects:** `EXPLAIN` (or, for `EXPLAIN ANALYZE`
  on mutating statements in a local scratch database only, always wrap in
  `BEGIN; EXPLAIN ANALYZE ...; ROLLBACK;`).
- **PostgreSQL / MySQL validation:** run only against a local ephemeral
  scratch instance if one is already configured for tests; never touch live
  or shared instances.

## Style reference

- **Standard guides:** the project's `.sqlfluff` or style guide comes first;
  otherwise Simon Holywell's SQL Style Guide and standard ANSI SQL
  conventions.
- **Defaults where the project says nothing:**
  - explicit column lists in `SELECT` and `INSERT` (avoid `SELECT *` and
    columnless `INSERT INTO t VALUES (...)`);
  - explicit `JOIN ... ON` syntax rather than comma-separated joins in `FROM`;
  - table-qualified column names in multi-table queries;
  - `snake_case` unquoted identifiers;
  - explicit `ORDER BY` (with a unique tie-breaker) whenever ordering or
    `LIMIT` matters;
  - explicit `BEGIN` / `COMMIT` boundaries for multi-statement mutations.
- Keyword casing (UPPER vs lower), indentation, and alias style (`AS`) are the
  project's decisions. This file never overrides them.

## Hazards

Each probe prints `HAZARD SHOWN` and exits 1 when the hazard reproduces.
For SQLite and ANSI-compatible probes, run against an in-memory SQLite
database in scratch; for PostgreSQL- or MySQL-specific hazards where the
target engine isn't running locally, trace by `path:line` and state clearly
that the finding is read only. Severity hints are defaults; rate by what the
shipped code actually does.

### Probe template

```bash
#!/usr/bin/env bash
# SQL-HNN: <what this shows>.
#
# Run: bash probe.sh
# Real if: prints "HAZARD SHOWN" and exits 1.
# Uses an in-memory SQLite database (via sqlite3 or python3's sqlite3 module).

run_sql() {
    if command -v sqlite3 >/dev/null 2>&1; then
        sqlite3 :memory: "$1"
    else
        python3 - "$1" <<'PY'
import sqlite3, sys
conn = sqlite3.connect(':memory:', isolation_level=None)
cur = conn.cursor()
def exec_stmt(stmt):
    stmt = stmt.strip()
    if stmt:
        cur.execute(stmt)
        if cur.description:
            for row in cur:
                print('|'.join('' if v is None else str(v) for v in row))
buf = ''
for part in sys.argv[1].split(';'):
    buf = f'{buf};{part}' if buf else part
    if sqlite3.complete_statement(buf + ';'):
        exec_stmt(buf)
        buf = ''
exec_stmt(buf)
PY
    fi
}

expected='...'
actual=$(run_sql "...")

if [[ $actual != "$expected" ]]; then
    printf 'HAZARD SHOWN: expected %q, got %q\n' "$expected" "$actual"
    exit 1
fi
echo "not shown"
```

### SQL-H01: three-valued `NULL` logic (`= NULL`, `!= NULL`, `NOT IN`)

- **What:** `x = NULL`, `x != NULL`, and `x <> NULL` evaluate to `UNKNOWN`
  (never true). `x NOT IN (SELECT y FROM ...)` returns **zero rows** whenever
  the subquery contains a single `NULL`.
- **Look for:** `= NULL`, `!= NULL`, `<> NULL` (use `IS NULL` / `IS NOT NULL`
  or `IS DISTINCT FROM`); `NOT IN (SELECT ...)` over nullable columns (use
  `NOT EXISTS (...)` or filter `WHERE y IS NOT NULL`).
- **Probe:** in SQLite, `SELECT count(*) FROM (SELECT 1 AS x) WHERE x NOT IN
  (2, NULL);` returns `0` instead of `1`.
- **Severity hint:** by harm; silently returning zero rows on a filter or
  exclusion check is at least major.

### SQL-H02: unbounded `UPDATE` or `DELETE`, and `OR`/`AND` precedence

- **What:** an `UPDATE` or `DELETE` missing a `WHERE` clause (or with an
  accidental `;` before `WHERE`) modifies or wipes every row in the table.
  Unparenthesized `WHERE a = 1 OR b = 2 AND c = 3` parses as
  `a = 1 OR (b = 2 AND c = 3)` because `AND` binds tighter than `OR`, which
  can bypass tenant or ownership filters.
- **Look for:** `UPDATE`/`DELETE` without `WHERE`; mixed `OR` and `AND`
  without explicit parentheses, especially alongside tenant/user scoping
  predicates (`tenant_id = ?`).
- **Probe:** `CREATE TABLE t(id INT, tenant INT, active INT); INSERT INTO t
  VALUES (1,1,0),(2,2,1); SELECT id FROM t WHERE tenant = 1 AND active = 1 OR
  id = 2;` returns row `2` from tenant `2`.
- **Severity hint:** critical when an unbounded mutation or broken tenant
  filter reaches production data; otherwise by harm.

### SQL-H03: `LIMIT`/`OFFSET` without deterministic `ORDER BY`

- **What:** SQL tables have no guaranteed physical order; `LIMIT` without
  `ORDER BY` (or with a non-unique sort key and no tie-breaker) returns
  arbitrary rows that shift across updates or query plans. Deep `OFFSET`
  pagination also duplicates or skips rows when rows are inserted/deleted
  between pages and scans `OFFSET + LIMIT` rows.
- **Look for:** `LIMIT` / `FETCH FIRST` without `ORDER BY`; `ORDER BY
  created_at LIMIT ...` without a unique tie-breaker (`id`); cursorless
  `OFFSET` pagination on frequently mutated or large tables.
- **Probe:** static check on the query plus inserting equal-timestamp rows
  and verifying order stability; rate tie-breaker absence by harm.
- **Severity hint:** moderate for unstable pagination or non-deterministic
  `LIMIT 1` picks; minor when any arbitrary row is genuinely acceptable.

### SQL-H04: `UNIQUE` constraints allow duplicate `NULL`s

- **What:** in standard SQL, `NULL` is never equal to `NULL`, so
  `UNIQUE (a, b)` allows unlimited duplicate `(1, NULL)` rows unless
  PostgreSQL 15+ `UNIQUE NULLS NOT DISTINCT` or a partial unique index
  (`WHERE b IS NULL`) is used.
- **Look for:** composite `UNIQUE` constraints or unique indexes where one or
  more columns are nullable and the code assumes at most one row per key.
- **Probe:** `CREATE TABLE t(a INT, b INT, UNIQUE(a, b)); INSERT INTO t VALUES
  (1, NULL), (1, NULL); SELECT count(*) FROM t;` gives `2`.
- **Severity hint:** by harm; duplicate logical records (e.g., default
  configs, soft-deleted keys) are at least moderate.

### SQL-H05: `LEFT JOIN` turned into `INNER JOIN` by `WHERE`

- **What:** filtering a column of the right-hand table in the `WHERE` clause
  (such as `WHERE r.status = 'active'`) evaluates to `UNKNOWN` for unmatched
  `NULL`-padded rows, silently dropping them and turning the `LEFT JOIN` into
  an `INNER JOIN`.
- **Look for:** `LEFT [OUTER] JOIN r ON ... WHERE r.<col> = ...` (conditions
  on `r` belong in the `ON` clause unless `WHERE r.id IS NULL` anti-join is
  intended).
- **Probe:** `CREATE TABLE a(id INT); CREATE TABLE b(a_id INT, ok INT);
  INSERT INTO a VALUES (1),(2); INSERT INTO b VALUES (1,1); SELECT a.id FROM a
  LEFT JOIN b ON b.a_id = a.id WHERE b.ok = 1;` returns only `1` (drops `2`).
- **Severity hint:** by harm; silently dropped rows in reports or lookups are
  at least major.

### SQL-H06: join fan-out inflating aggregates (`SUM`, `COUNT`)

- **What:** joining two one-to-many child tables (or a non-unique lookup
  table) before computing `SUM()`, `COUNT()`, or `AVG()` multiplies parent
  rows and silently inflates totals.
- **Look for:** `SUM()` / `COUNT()` across queries joining multiple child
  tables without pre-aggregating in a CTE/subquery (or using `COUNT(DISTINCT)`
  where appropriate).
- **Probe:** `CREATE TABLE o(id INT, amt INT); CREATE TABLE t(o_id INT, tag
  TEXT); INSERT INTO o VALUES (1, 100); INSERT INTO t VALUES (1,'a'),(1,'b');
  SELECT sum(o.amt) FROM o JOIN t ON t.o_id = o.id;` gives `200` instead of
  `100`.
- **Severity hint:** by harm; inflated billing, metrics, or inventory counts
  are major or critical.

### SQL-H07: `COUNT(*)` vs `COUNT(col)` and `SUM()`/`AVG()` returning `NULL`

- **What:** `COUNT(col)` skips `NULL` values while `COUNT(*)` counts all rows;
  `SUM()` and `AVG()` return `NULL` (not `0`) over an empty set, and arithmetic
  with `NULL` yields `NULL`.
- **Look for:** `SUM()` / `AVG()` used without `COALESCE(..., 0)` where
  callers or SQL expressions expect a number; `COUNT(nullable_col)` where row
  count was meant.
- **Probe:** `CREATE TABLE t(v INT); SELECT sum(v), sum(v) + 10 FROM t;` gives
  `NULL, NULL`.
- **Severity hint:** by harm.

### SQL-H08: non-sargable predicates and unindexed foreign keys

- **What:** wrapping an indexed column in a function or expression
  (`LOWER(email) = ?`, `DATE(created_at) = ?`, `col + 1 = 10`, or leading
  wildcard `LIKE '%term'`) prevents B-tree index usage unless a matching
  expression/functional or trigram index exists. Unindexed foreign keys cause
  full table scans on child joins and parent `DELETE`/`UPDATE` checks.
- **Look for:** functions/casts on indexed columns in `WHERE`/`JOIN`; leading
  `%` in `LIKE` on large tables; new `REFERENCES` columns without a matching
  index (note PostgreSQL does not auto-index foreign keys, unlike MySQL).
- **Probe:** `EXPLAIN QUERY PLAN` (SQLite) or `EXPLAIN` (PostgreSQL/MySQL)
  showing a full `SCAN` instead of an index `SEARCH`.
- **Severity hint:** moderate on tables that grow with usage; minor on tiny
  static lookup tables.

### SQL-H09: integer division and floating-point money

- **What:** in PostgreSQL and SQLite, `int / int` truncates toward zero
  (`1 / 2 = 0`), while MySQL promotes to decimal (`0.5000`). Storing money or
  exact quantities in `FLOAT`, `REAL`, or `DOUBLE PRECISION` introduces binary
  rounding errors.
- **Look for:** integer columns divided without casting one operand to
  `NUMERIC`/`DOUBLE`; `FLOAT`/`REAL`/`DOUBLE` columns used for prices,
  balances, tax rates, or exact percentages (use `NUMERIC(p, s)`/`DECIMAL` or
  integer minor units).
- **Probe:** in SQLite, `SELECT 1 / 2, (0.1 + 0.2) = 0.3;` gives `0, 0`.
- **Severity hint:** by harm; financial rounding or truncated ratios in
  calculations are at least major.

### SQL-H10: unescaped `LIKE` wildcards (`%`, `_`) in input

- **What:** binding a user string into `LIKE ? || '%'` or `'%' || ? || '%'`
  prevents SQL injection, but does **not** escape `%` and `_` inside the user
  value: `_` matches any single character and `%` matches everything.
- **Look for:** `LIKE` / `ILIKE` with bound user input and no `ESCAPE '\'`
  clause (or application-side escaping of `\`, `%`, `_`).
- **Probe:** `CREATE TABLE u(name TEXT); INSERT INTO u VALUES ('alice'),
  ('bob'); SELECT count(*) FROM u WHERE name LIKE '%' || '%' || '%';` matches
  all rows (`2`).
- **Severity hint:** by harm; prefix/lookup bypass or unintended broad scan
  is at least moderate.

### SQL-H11: SQLite foreign keys ignored and weak type affinity

- **What:** SQLite parses `FOREIGN KEY` constraints but does **not** enforce
  them unless `PRAGMA foreign_keys = ON` is run on every connection. Without
  `STRICT` (3.37+), SQLite also accepts strings in `INTEGER` columns silently.
- **Look for:** SQLite schemas declaring `REFERENCES` without connection
  initialization executing `PRAGMA foreign_keys = ON`; SQLite tables expecting
  strict typing without `STRICT` or `CHECK(typeof(col) = ...)`.
- **Probe:** `CREATE TABLE p(id INT PRIMARY KEY); CREATE TABLE c(p_id INT
  REFERENCES p(id)); INSERT INTO c VALUES ('not-an-int'); SELECT p_id FROM c;`
  succeeds and returns `'not-an-int'` with no error.
- **Severity hint:** by harm; silent orphan rows or corrupted types in SQLite
  are at least moderate.

### SQL-H12: `SELECT *` and positional `INSERT INTO t VALUES (...)`

- **What:** `SELECT *` and columnless `INSERT INTO t VALUES (...)` depend on
  physical column order; adding, reordering, or dropping a column breaks
  callers or silently swaps values into the wrong columns, and `SELECT *` can
  expose newly added sensitive columns (hashes, tokens) to APIs.
- **Look for:** `SELECT *` in application queries, views, or API projections;
  `INSERT INTO t VALUES (...)` without an explicit column list; `ORDER BY 1`
  in dynamic queries.
- **Probe:** add a column before an existing one in a scratch copy and run the
  positional `INSERT`: values land in the wrong columns or fail.
- **Severity hint:** moderate in application queries and migrations; minor in
  ad-hoc diagnostic scripts.

### SQL-H13: non-deterministic `GROUP BY` columns

- **What:** in SQLite, and in MySQL when `ONLY_FULL_GROUP_BY` is disabled,
  selecting a non-aggregated column not listed in `GROUP BY` silently returns
  an arbitrary row's value instead of raising an error.
- **Look for:** `SELECT a, b, count(*) FROM t GROUP BY a` where `b` is neither
  aggregated nor functionally dependent on `a`.
- **Probe:** `CREATE TABLE t(g INT, v TEXT); INSERT INTO t VALUES (1,'a'),
  (1,'b'); SELECT g, v, count(*) FROM t GROUP BY g;` silently returns one
  arbitrary `v` in SQLite (and errors in PostgreSQL).
- **Severity hint:** by harm; silent arbitrary values in reports or queries
  are at least moderate.

### SQL-H14: naive `TIMESTAMP` and transaction-scoped `NOW()`

- **What:** `TIMESTAMP` (without time zone) loses offset across server
  timezone and DST transitions; prefer `TIMESTAMPTZ` (PostgreSQL) or explicit
  UTC ISO-8601 / Unix epoch (SQLite). In PostgreSQL, `NOW()` and
  `CURRENT_TIMESTAMP` stay frozen at the **transaction start time**, not the
  current wall clock (`clock_timestamp()`).
- **Look for:** `TIMESTAMP` (without `WITH TIME ZONE`) in PostgreSQL schemas;
  `NOW()` used inside a long transaction to measure elapsed duration or order
  multiple steps within one transaction.
- **Probe:** in PostgreSQL, `BEGIN; SELECT now(); SELECT pg_sleep(1); SELECT
  now(); COMMIT;` prints the exact same timestamp twice.
- **Severity hint:** by harm; DST ambiguity or wrong durations are at least
  moderate.

### SQL-H15: blocking DDL and non-transactional migrations

- **What:** in PostgreSQL, `CREATE INDEX` without `CONCURRENTLY` blocks
  writes for the duration of the build; `ALTER TABLE ... ALTER COLUMN TYPE`
  and `ADD COLUMN ... NOT NULL` with a volatile default rewrite the table
  under an `ACCESS EXCLUSIVE` lock (blocking reads and writes), and
  `ADD CONSTRAINT` without `NOT VALID` scans the table under lock. In MySQL,
  DDL implicitly commits open transactions, leaving partial migrations on
  failure.
- **Look for:** migrations running `CREATE INDEX` without `CONCURRENTLY` on
  existing tables; `ALTER COLUMN TYPE`, `ADD CONSTRAINT` without `NOT VALID` +
  `VALIDATE CONSTRAINT`, or missing `lock_timeout` in PostgreSQL; multi-DDL
  migrations assuming rollback in MySQL.
- **Probe:** static inspection or `squawk` against the migration file.
- **Severity hint:** critical or major on live production tables; minor on
  brand-new empty tables created in the same migration.

### SQL-H16: check-then-act outside atomic SQL

- **What:** issuing a `SELECT` to check existence, balance, or status and then
  running `INSERT` or `UPDATE` in a separate statement races under concurrent
  transactions (double inserts, negative balances, lost updates).
- **Look for:** `SELECT` followed by `INSERT`/`UPDATE` in application code or
  scripts without `INSERT ... ON CONFLICT` / `ON DUPLICATE KEY UPDATE`,
  conditional `UPDATE ... WHERE <expected>`, or `SELECT ... FOR UPDATE`.
- **Probe:** two concurrent connections running the `SELECT`-then-`UPDATE`
  sequence in scratch both pass the check and overwrite each other.
- **Severity hint:** by harm; lost updates or double spends on concurrent
  paths are major or critical.

### SQL-H17: `UNION` silently deduplicating vs `UNION ALL`

- **What:** `UNION` sorts or hashes the entire result set to remove duplicate
  rows, adding cost and silently dropping legitimate duplicates when
  `UNION ALL` was meant.
- **Look for:** `UNION` combining disjoint branches or event/ledger rows where
  duplicates are valid or impossible.
- **Probe:** `SELECT 1 UNION SELECT 1;` returns 1 row; `SELECT 1 UNION ALL
  SELECT 1;` returns 2 rows.
- **Severity hint:** by harm; dropped legitimate rows are major, unnecessary
  deduplication cost is minor/moderate.

### SQL-H18: MySQL `utf8` (`utf8mb3`) truncation and dialect operator traps

- **What:** MySQL's `CHARSET=utf8` aliases 3-byte `utf8mb3` and rejects or
  silently truncates 4-byte UTF-8 characters (emoji, some CJK); `a || b` is
  logical `OR` in MySQL (unless `PIPES_AS_CONCAT`), not string concatenation.
- **Look for:** `CHARACTER SET utf8` or `utf8_general_ci` in MySQL/MariaDB
  DDL (use `utf8mb4` and `utf8mb4_0900_ai_ci` or `utf8mb4_unicode_ci`); `||`
  used for string concatenation in MySQL queries (use `CONCAT()`).
- **Probe:** static check on MySQL DDL/queries, or test inserting `'🚀'` into
  a `utf8` column on a local scratch MySQL instance.
- **Severity hint:** major where user-supplied Unicode text hits the column or
  `||` produces `0`/`1` instead of concatenated strings.

### SQL-H19: empty `IN ()` lists and unbounded parameter lists

- **What:** `WHERE id IN ()` is a syntax error in PostgreSQL, MySQL, and ANSI
  SQL (while SQLite silently treats it as false, hiding the bug in SQLite
  tests). Dynamically expanding thousands of `?, ?, ...` placeholders hits
  driver/engine parameter limits (SQLite `SQLITE_MAX_VARIABLE_NUMBER`,
  PostgreSQL 65,535) and thrashes prepared-statement caches.
- **Look for:** `IN (...)` built dynamically from a list that may be empty or
  unbounded in length (guard the empty case early; use `= ANY($1)` in
  PostgreSQL or a temp table / `json_each()` in SQLite for large lists).
- **Probe:** pass an empty list to the query builder and inspect the generated
  SQL (`IN ()`).
- **Severity hint:** by harm; a crash on empty input in production Postgres/MySQL
  is major.

### SQL-H20: `TRUNCATE`, `CASCADE`, and `ON DELETE CASCADE` blast radius

- **What:** `DROP TABLE ... CASCADE`, `TRUNCATE ... CASCADE`, and `ON DELETE
  CASCADE` can silently wipe dependent tables, views, or audit records;
  `TRUNCATE` bypasses `ON DELETE` row triggers and cannot be rolled back in
  MySQL.
- **Look for:** `CASCADE` in migrations; `ON DELETE CASCADE` on parent tables
  referenced by audit logs, billing records, or shared entities (prefer
  `RESTRICT` / `NO ACTION` or `SET NULL`).
- **Probe:** insert parent + child rows in scratch, delete the parent, and
  verify whether dependent records were unexpectedly wiped.
- **Severity hint:** critical or major where financial, audit, or shared user
  data can be silently deleted.

## Unsafe APIs

| Construct / Pattern | Risk | Safe alternative |
|---|---|---|
| SQL built by string concatenation, f-strings, or template interpolation with input | SQL injection | bound parameters (`$1`, `?`, `:name`, `%s` via driver); allow-listed maps for dynamic identifiers (`ORDER BY` columns, table names) |
| Dynamic identifiers (table/column/schema names) interpolated without quoting or allow-list | SQL injection (bound parameters cannot substitute identifiers) | map input through a fixed allow-list of known identifiers; quote with `psycopg.sql.Identifier` / `format('%I', ...)` only for trusted metadata |
| `LIKE` with unescaped user input (`LIKE '%' \|\| ? \|\| '%'`) | wildcard injection (`%`, `_`) causing broad matches or scans (SQL-H10) | escape `\`, `%`, `_` and specify `ESCAPE '\'` |
| PostgreSQL `SECURITY DEFINER` functions without `SET search_path = pg_catalog, ...` | privilege escalation via attacker-controlled `search_path` | pin `SET search_path = pg_catalog, <schema>` on every `SECURITY DEFINER` function |
| `COPY ... FROM PROGRAM` / `LOAD_FILE()` / `INTO OUTFILE` reachable from input | host command execution or arbitrary file read/write | never expose to untrusted input; restrict DB role privileges |
| Plaintext passwords or tokens stored in tables or passed in SQL migration literals | credential exposure in backups, logs, and git | hash passwords (Argon2/bcrypt/scrypt) in the app; supply runtime secrets outside SQL files |
| Application connecting as DB superuser (`postgres`, `root`) | unrestricted schema modification and host-level features | dedicated least-privilege application role (separate from migration role where feasible) |

## Idioms

Prefer these, and report their reimplementation where it adds code or risk:

- **Nulls and existence:** `IS NULL`, `IS NOT NULL`, `IS DISTINCT FROM`,
  `COALESCE()`, and `NOT EXISTS` rather than `NOT IN (SELECT ...)`.
- **Joins:** explicit `INNER JOIN` / `LEFT JOIN ... ON`; put right-table
  filters in `ON` for `LEFT JOIN`; pre-aggregate child tables in CTEs or
  subqueries before joining to avoid fan-out.
- **Atomic writes:** `INSERT ... ON CONFLICT` (PostgreSQL/SQLite) or
  `INSERT ... ON DUPLICATE KEY UPDATE` (MySQL), `RETURNING` where supported,
  and conditional `UPDATE ... WHERE <expected>` for optimistic concurrency.
- **Pagination:** keyset (seek) pagination (`WHERE (created_at, id) < (?, ?)
  ORDER BY created_at DESC, id DESC LIMIT N`) over deep `OFFSET`.
- **Safe PostgreSQL migrations:** `CREATE INDEX CONCURRENTLY`, `ADD CONSTRAINT
  ... NOT VALID` followed by `VALIDATE CONSTRAINT`, and explicit
  `SET lock_timeout = '...'` before DDL.
- **Types:** `TIMESTAMPTZ` (PostgreSQL) or explicit UTC for timestamps;
  `NUMERIC`/`DECIMAL` or integer minor units for money; `utf8mb4` in MySQL;
  `STRICT` + `PRAGMA foreign_keys = ON` in SQLite.
- **Parameters for lists:** `= ANY($1)` (PostgreSQL array parameter) or
  `json_each()` / temp table (SQLite) rather than huge dynamic `IN (?, ?, ...)`.

## Packaging

- **Where schema and DB dependencies are declared:** migration directories
  (`migrations/`, `alembic/`, `flyway/`, `liquibase/`, `prisma/`), ORM models,
  extension scripts (`CREATE EXTENSION`), `sqlc.yaml`, and container/IaC
  engine versions.
- **Where the policy is usually stated:** contributor guide, database/migration
  docs, `.sqlfluff`, `.squawk.toml`, and CI migration checks.
- **Checks:**
  - migration filenames and version numbers follow the project's sequence and
    do not edit already-applied historical migrations;
  - every required PostgreSQL extension (`pgcrypto`, `citext`, `pg_trgm`,
    `uuid-ossp`) is declared/installed in migrations and supported on the
    project's target engine;
  - migration files match the project's rollback policy (down migrations where
    used, or expand-and-contract steps for zero-downtime deploys);
  - SQLite connection factories consistently apply required pragmas
    (`foreign_keys = ON`, `journal_mode = WAL`, `busy_timeout`).

## Known false positives

Do not report these as hazards:

- `SELECT *` inside `EXISTS (SELECT 1 ...)` / `EXISTS (SELECT * ...)` (the
  planner ignores the select list), or inside a test fixture/migration helper
  explicitly copying identical table schemas.
- `CREATE INDEX` without `CONCURRENTLY` on a brand-new empty table created in
  the same migration.
- `WHERE r.id IS NULL` on a `LEFT JOIN` (that is an intentional anti-join,
  not SQL-H05).
- `LIMIT 1` without `ORDER BY` when the query genuinely checks existence or
  picks any arbitrary sample row and says so.
- `UNION` (not `UNION ALL`) when deduplication is actually required.
- `COUNT(col)` when intentionally counting only non-null values.
- `TIMESTAMP` without time zone when storing civil wall-clock dates/times
  (such as local store opening hours or recurring calendar times paired with
  an explicit IANA timezone column).
- `ON DELETE CASCADE` on purely owned child/join tables (such as tag links or
  ephemeral session rows) where cascading deletion is the intended lifecycle.
- Dynamic table or column names constructed exclusively from a compile-time
  constant or strict allow-list map.
- SQLFluff/Squawk rules explicitly disabled with a rule code and a clear
  reason (`-- noqa: ...` or `-- squawk-ignore ...`). A blanket disable with
  no code is a minor finding.
