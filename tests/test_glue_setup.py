import boto3
from moto import mock_aws

import manage_pipeline
import raw_to_silver
import silver_to_gold
from tables import SOURCE_PREFIXES, SOURCE_TABLES


def test_extraction_silver_and_gold_agree_on_the_table_list():
    from_extract = {f"{t.database}.{t.name}": t.key_column for t in SOURCE_TABLES}
    from_silver = {name: r["primary_key"] for name, r in raw_to_silver.CLEANING_RULES.items()}
    from_gold = {f"{d}.{t}" for d, ts in silver_to_gold.SILVER_TABLES.items() for t in ts}
    assert from_extract == from_silver
    assert from_gold == set(from_extract)
    assert silver_to_gold.PREFIXES == SOURCE_PREFIXES
    assert set(manage_pipeline.GOLD_DATASETS) == set(
        silver_to_gold.GOLD_DATASETS) | {"data_quality_results"}


def test_parent_tables_are_processed_first():
    order = list(raw_to_silver.CLEANING_RULES)
    for name, table_rules in raw_to_silver.CLEANING_RULES.items():
        for _, parent, _ in table_rules["parents"]:
            assert order.index(parent) < order.index(name)


def test_deploy_is_repeatable(monkeypatch):
    monkeypatch.setenv("AWS_ACCESS_KEY_ID", "test")
    monkeypatch.setenv("AWS_SECRET_ACCESS_KEY", "test")
    region = "ap-southeast-2"
    with mock_aws():
        s3 = boto3.client("s3", region_name=region)
        s3.create_bucket(Bucket="lake",
                         CreateBucketConfiguration={"LocationConstraint": region})
        glue = boto3.client("glue", region_name=region)
        role = "arn:aws:iam::123456789012:role/test"
        manage_pipeline.deploy(glue, s3, "lake", role)
        # moto has no update_crawler, so record the calls of the second run.
        seen = []
        monkeypatch.setattr(glue, "update_crawler", lambda **kw: seen.append(kw["Name"]))
        manage_pipeline.deploy(glue, s3, "lake", role)
        assert len(seen) == 7
        assert len(glue.get_crawlers()["Crawlers"]) == 7
        assert len(glue.get_jobs()["Jobs"]) == 2
