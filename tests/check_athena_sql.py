"""Check the SQL in athena/ against a local run (uses DuckDB, not real Athena).

    python tests/check_athena_sql.py lake
"""
import sys
from pathlib import Path

import duckdb
import sqlglot
from sqlglot import exp

ROOT = Path(__file__).resolve().parents[1]
PREFIXES = {"banking_cbs": "cbs", "internet_banking": "ib", "mobile_banking": "mb"}


def register(con, schema, name, folder):
    con.execute(f"CREATE VIEW {schema}.{name} AS SELECT * FROM read_parquet('{folder}/*.parquet')")


def main(lake):
    lake = Path(lake).resolve()
    con = duckdb.connect()
    con.execute("CREATE SCHEMA bankflow_silver")
    con.execute("CREATE SCHEMA bankflow_gold")
    for database, prefix in PREFIXES.items():
        for folder in (lake / "processed" / database).iterdir():
            register(con, "bankflow_silver", f"{prefix}_{folder.name}", folder)
    for folder in (lake / "curated").iterdir():
        register(con, "bankflow_gold", folder.name, folder)

    problems = 0
    files = sorted((ROOT / "athena").rglob("*.sql"), key=lambda p: (p.parent.name != "ddl", p))
    for path in files:
        statements = [s for s in sqlglot.parse(path.read_text(), read="athena") if s]
        for number, statement in enumerate(statements, 1):
            label = f"{path.relative_to(ROOT)} #{number}"
            # DuckDB cannot do the CTAS part, so only run its SELECT
            if isinstance(statement, exp.Create) and statement.kind == "TABLE":
                statement = statement.expression
            try:
                cursor = con.execute(statement.sql(dialect="duckdb"))
                if "validate" in path.name:
                    columns = [c[0] for c in cursor.description]
                    if "result" in columns:
                        row = cursor.fetchone()
                        print(f"{row[columns.index('result')]}  {row[0]}")
                        problems += row[columns.index("result")] != "PASS"
                        continue
                rows = cursor.fetchall()
                print(f"ok    {label} ({len(rows)} rows)")
            except Exception as error:
                problems += 1
                print(f"ERROR {label}: {error}")
    print(f"{problems} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "lake"))
