"""Copy the three banking databases to S3 as Parquet.

  python extraction/src/extract.py                      # to S3
  python extraction/src/extract.py --output-dir lake    # to a local folder
  python extraction/src/extract.py --full               # read everything again
"""
import argparse
import io
import logging
import sys
import uuid
from datetime import datetime, timedelta, timezone

import pandas as pd
import pyarrow as pa
import pyarrow.parquet as pq

from config import read_config
from postgres import table_schema, connect
from storage import LocalStorage, S3Storage
from tables import SOURCE_TABLES

log = logging.getLogger("extract")

# Extra columns so we know which run each row came from.
LINEAGE_COLUMNS = (
    pa.field("extract_run_id", pa.string()),
    pa.field("extract_timestamp", pa.timestamp("us")),
    pa.field("extract_type", pa.string()),
    pa.field("source_database", pa.string()),
    pa.field("source_table", pa.string()),
)


def bookmark_path(table):
    return f"control/watermarks/{table.database}/{table.name}.json"


def make_query(table, bookmark, lookback_days):
    # table names come from tables.py, never from user input
    if table.load_mode == "full" or bookmark is None:
        return f"SELECT * FROM {table.name}", (), "FULL"

    if table.load_mode == "append":
        sql = f"SELECT * FROM {table.name} WHERE {table.key_column} > %s"
        return sql, (bookmark["last_key"],), "INCREMENTAL"

    cutoff = datetime.fromisoformat(bookmark["last_run_at"]) - timedelta(days=lookback_days)
    sql = (
        f"SELECT * FROM {table.name} "
        f"WHERE {table.key_column} > %s OR updated_at >= %s"
    )
    return sql, (bookmark["last_key"], cutoff), "INCREMENTAL"


def make_parquet(records, schema, lineage):
    names = [field.name for field in schema]
    data_frame = pd.DataFrame(records, columns=names, dtype=object)
    for name, value in lineage.items():
        data_frame[name] = value

    all_columns = pa.schema(list(schema) + list(LINEAGE_COLUMNS))
    parquet_table = pa.Table.from_pandas(data_frame, schema=all_columns, preserve_index=False)

    out = io.BytesIO()
    pq.write_table(parquet_table, out, compression="snappy")
    return out.getvalue()


def copy_table(cur, table, lake, run_id, run_started, cfg, reload_all):
    bookmark = None
    if table.load_mode != "full" and not reload_all:
        bookmark = lake.read_json(bookmark_path(table))

    if bookmark is not None:
        cur.execute(f"SELECT max({table.key_column}) FROM {table.name}")
        top_key = cur.fetchone()[0]
        if top_key is None or top_key < bookmark["last_key"]:
            log.warning("%s.%s: source looks reloaded, running a full extract",
                        table.database, table.name)
            bookmark = None

    sql, params, load_kind = make_query(table, bookmark, cfg.lookback_days)
    schema = table_schema(cur, table.name)
    cur.execute(sql, params)
    col_names = [column[0] for column in cur.description]
    if col_names != schema.names:
        raise ValueError(f"Column order mismatch: {col_names} != {schema.names}")
    records = cur.fetchall()

    outcome = {"extract_type": load_kind, "rows": len(records), "location": None}

    if load_kind == "FULL":
        cur.execute(f"SELECT count(*) FROM {table.name}")
        source_count = cur.fetchone()[0]
        if source_count != len(records):
            raise ValueError(f"Row count mismatch: source {source_count}, read {len(records)}")

    # nothing new means no file. a full read always writes one, even if empty
    if records or load_kind == "FULL":
        file_path = (
            f"raw/{table.database}/{table.name}/"
            f"ingest_date={run_started:%Y-%m-%d}/run_id={run_id}/{table.name}.parquet"
        )
        lineage = {
            "extract_run_id": run_id,
            "extract_timestamp": run_started.replace(tzinfo=None),
            "extract_type": load_kind,
            "source_database": table.database,
            "source_table": table.name,
        }
        lake.write_bytes(file_path, make_parquet(records, schema, lineage))
        outcome["location"] = lake.uri(file_path)

    # remember where we got to, only after the file is saved
    if table.load_mode != "full":
        key_index = col_names.index(table.key_column)
        key_values = [row[key_index] for row in records]
        if bookmark is not None:
            key_values.append(bookmark["last_key"])
        if key_values:
            lake.write_json(bookmark_path(table), {
                "last_key": max(key_values),
                "last_run_at": run_started.replace(tzinfo=None).isoformat(),
                "run_id": run_id,
            })

    return outcome


def run_load(tables, lake, cfg, reload_all=False, open_db=connect):
    # one bad table should not stop the rest
    run_started = datetime.now(timezone.utc)
    run_id = f"{run_started:%Y%m%dT%H%M%SZ}-{uuid.uuid4().hex[:8]}"
    outcomes = []
    log.info("Run %s started", run_id)

    for database in dict.fromkeys(table.database for table in tables):
        db_tables = [table for table in tables if table.database == database]
        try:
            conn = open_db(cfg, database)
        except Exception as err:
            log.error("Cannot connect to %s: %s", database, err)
            outcomes.extend(
                {"table": f"{database}.{t.name}", "status": "FAILED", "error": str(err)}
                for t in db_tables
            )
            continue

        try:
            cur = conn.cursor()
            for table in db_tables:
                full_name = f"{database}.{table.name}"
                cur.execute("SAVEPOINT table_extract")
                try:
                    outcome = copy_table(
                        cur, table, lake, run_id, run_started, cfg, reload_all
                    )
                    cur.execute("RELEASE SAVEPOINT table_extract")
                    log.info("%-35s %-11s %7d rows", full_name, outcome["extract_type"], outcome["rows"])
                    outcomes.append({"table": full_name, "status": "SUCCESS", **outcome})
                except Exception as err:
                    cur.execute("ROLLBACK TO SAVEPOINT table_extract")
                    log.exception("%s failed", full_name)
                    outcomes.append({"table": full_name, "status": "FAILED", "error": str(err)})
        finally:
            conn.close()

    run_report = {"run_id": run_id, "started_at": run_started.isoformat(), "tables": outcomes}
    lake.write_json(f"control/run_manifests/{run_id}.json", run_report)
    return run_report


def parse_args(argv=None):
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--output-dir", help="write to a local folder instead of S3")
    parser.add_argument("--database", help="only this source database")
    parser.add_argument("--table", help="only this table name")
    parser.add_argument("--full", action="store_true", help="ignore watermarks")
    return parser.parse_args(argv)


def main(argv=None):
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
    args = parse_args(argv)
    cfg = read_config()

    tables = [
        t for t in SOURCE_TABLES
        if args.database in (None, t.database) and args.table in (None, t.name)
    ]
    if not tables:
        raise SystemExit("No table matches --database/--table. See extraction/src/tables.py.")

    if args.output_dir:
        lake = LocalStorage(args.output_dir)
    elif cfg.s3_bucket:
        lake = S3Storage(cfg.s3_bucket, cfg.aws_region)
    else:
        raise SystemExit("Set S3_BUCKET in .env, or use --output-dir.")

    run_report = run_load(tables, lake, cfg, reload_all=args.full)
    failed = [r for r in run_report["tables"] if r["status"] == "FAILED"]
    log.info("Run %s finished: %d ok, %d failed", run_report["run_id"],
             len(run_report["tables"]) - len(failed), len(failed))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
