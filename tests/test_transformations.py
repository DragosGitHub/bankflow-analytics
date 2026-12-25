# skipped when pyspark is not installed
from datetime import datetime

import pytest

pytest.importorskip("pyspark")

import raw_to_silver as silver  # noqa: E402


@pytest.fixture(scope="module")
def spark():
    session = silver.build_spark()
    yield session
    session.stop()


def test_latest_version_wins_and_old_full_loads_are_ignored(spark):
    day = lambda n: datetime(2026, 1, n)  # noqa: E731
    bronze = spark.createDataFrame(
        [(1, "PENDING", "FULL", day(1), "a"), (9, "OLD", "FULL", day(1), "a"),
         (1, "PENDING", "FULL", day(2), "b"), (1, "COMPLETED", "INCREMENTAL", day(3), "c"),
         (2, "NEW", "INCREMENTAL", day(3), "c")],
        "id int, status string, extract_type string, extract_timestamp timestamp, "
        "extract_run_id string")
    rows = silver.latest_rows(bronze, {"primary_key": "id", "mode": "history"}).collect()
    assert {(r.id, r.status) for r in rows} == {(1, "COMPLETED"), (2, "NEW")}


def test_cleaning_keeps_sme_and_mixed_case_names(spark):
    data = spark.createDataFrame(
        [(1, "  McDonald ", "ALICE@EXAMPLE.COM ", "sme"), (2, "JEAN", "", "Retail")],
        "customer_id int, last_name string, email string, customer_segment string")
    rule = silver.make_rule("customer_id", ["email"], names=["last_name"], lower=["email"])
    first, second = silver.clean_text(data, rule).orderBy("customer_id").collect()
    assert (first.last_name, first.email, first.customer_segment) == (
        "McDonald", "alice@example.com", "SME")
    assert (second.last_name, second.email) == ("Jean", None)


def test_invalid_rows_are_rejected_with_a_reason(spark):
    parents = {"p": spark.createDataFrame([(500, 1)], "account_id int, customer_id int")}
    data = spark.createDataFrame(
        [(1, 500, 1, 10.0), (2, 500, 2, 10.0), (3, 500, 1, -5.0)],
        "id int, account_id int, customer_id int, amount double")
    rule = silver.make_rule(
        "id", [], positive=["amount"],
        parents=[(["account_id", "customer_id"], "p", ["account_id", "customer_id"])])
    good, bad = silver.split_good_and_bad(data, rule, parents)
    assert [r.id for r in good.collect()] == [1]
    why_by_id = {r.id: r.reject_reason for r in bad.collect()}
    assert "no matching row" in why_by_id[2] and "non-positive amount" in why_by_id[3]
