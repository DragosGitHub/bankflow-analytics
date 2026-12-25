import io
from datetime import datetime, timezone
from decimal import Decimal

import boto3
import pyarrow as pa
import pyarrow.parquet as pq
import pytest
from moto import mock_aws

import extract
from storage import LocalStorage, S3Storage
from tables import SOURCE_TABLES, TableSpec

BOOKMARK = {"last_key": 10, "last_run_at": "2026-12-20T00:00:00"}


def test_sixteen_business_tables_and_no_reference_copies():
    assert len(SOURCE_TABLES) == 16
    assert not [t for t in SOURCE_TABLES if t.name.endswith("_reference")]


def test_first_run_is_full():
    table = TableSpec("db", "events", "event_id", "append")
    assert extract.make_query(table, None, 7)[2] == "FULL"


def test_append_reads_only_new_keys():
    table = TableSpec("db", "events", "event_id", "append")
    sql, params, kind = extract.make_query(table, BOOKMARK, 7)
    assert kind == "INCREMENTAL" and params == (10,)
    assert "updated_at" not in sql


def test_upsert_also_rereads_recently_updated_rows():
    table = TableSpec("db", "payments", "payment_id", "upsert")
    sql, params, _ = extract.make_query(table, BOOKMARK, 7)
    assert "updated_at >= %s" in sql
    assert params == (10, datetime(2026, 12, 13))


def test_parquet_keeps_decimals_nulls_and_adds_metadata():
    schema = pa.schema([("id", pa.int32()), ("amount", pa.decimal128(18, 2)),
                        ("note", pa.string())])
    lineage = {"extract_run_id": "r1", "extract_timestamp": datetime(2026, 1, 1),
                "extract_type": "FULL", "source_database": "db", "source_table": "t"}
    data = extract.make_parquet([(1, Decimal("10.50"), None)], schema, lineage)
    table = pq.read_table(io.BytesIO(data))
    assert table.schema.field("amount").type == pa.decimal128(18, 2)
    assert table.schema.field("note").type == pa.string()
    assert table.to_pylist()[0]["amount"] == Decimal("10.50")
    assert table.to_pylist()[0]["extract_run_id"] == "r1"


class FakeCursor:
    description = [("id",)]

    def execute(self, sql, params=()):
        if "information_schema" in sql:
            self.rows = [("id", "integer", 32, 0)]
        elif sql.startswith("SELECT * FROM bad"):
            raise RuntimeError("boom")
        elif sql.startswith("SELECT count"):
            self.rows = [(1,)]
        else:
            self.rows = [(1,)]

    def fetchall(self):
        return self.rows

    def fetchone(self):
        return self.rows[0]


class FakeConnection:
    def cursor(self):
        return FakeCursor()

    def close(self):
        pass


def test_one_failed_table_is_recorded_and_the_rest_continue(tmp_path):
    tables = [TableSpec("db", "bad", "id", "full"), TableSpec("db", "good", "id", "full")]
    run_report = extract.run_load(
        tables, LocalStorage(tmp_path), cfg=type("S", (), {"lookback_days": 7})(),
        open_db=lambda cfg, database: FakeConnection())
    assert [r["status"] for r in run_report["tables"]] == ["FAILED", "SUCCESS"]
    assert list(tmp_path.glob("raw/db/good/*/*/good.parquet"))
    assert not list(tmp_path.glob("raw/db/bad/**/*.parquet"))


def test_s3_storage_round_trip_and_missing_watermark(monkeypatch):
    monkeypatch.setenv("AWS_ACCESS_KEY_ID", "test")
    monkeypatch.setenv("AWS_SECRET_ACCESS_KEY", "test")
    with mock_aws():
        client = boto3.client("s3", region_name="ap-southeast-2")
        client.create_bucket(Bucket="lake", CreateBucketConfiguration={
            "LocationConstraint": "ap-southeast-2"})
        lake = S3Storage("lake", "ap-southeast-2", client=client)
        assert lake.read_json("control/none.json") is None
        lake.write_json("control/a.json", {"last_key": 3})
        assert lake.read_json("control/a.json") == {"last_key": 3}
