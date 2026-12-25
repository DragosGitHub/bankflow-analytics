"""Create the Glue resources and run the pipeline.

  python glue/scripts/manage_pipeline.py deploy
  python glue/scripts/manage_pipeline.py run
"""
import argparse
import json
import os
import sys
import time
from pathlib import Path

import boto3
from dotenv import load_dotenv

PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "extraction" / "src"))
from tables import SOURCE_PREFIXES, SOURCE_TABLES  # noqa: E402

GLUE_VERSION = "5.1"
DATABASES = ("bankflow_bronze", "bankflow_silver", "bankflow_gold")
JOBS = {
    "bankflow-raw-to-silver": "raw_to_silver.py",
    "bankflow-silver-to-gold": "silver_to_gold.py",
}
GOLD_DATASETS = (
    "customer_360", "daily_transaction_summary", "branch_performance", "loan_portfolio",
    "digital_banking_daily", "mobile_feature_usage", "data_quality_results",
)


def crawler_definitions(bucket):
    # one folder per table, otherwise Glue may merge tables with similar columns
    specs = {}
    for layer, folder in (("bronze", "raw"), ("silver", "processed")):
        for database, prefix in SOURCE_PREFIXES.items():
            specs[f"bankflow-{layer}-{prefix}"] = {
                "DatabaseName": f"bankflow_{layer}",
                "TablePrefix": f"{prefix}_",
                "Targets": {"S3Targets": [
                    {"Path": f"s3://{bucket}/{folder}/{database}/{t.name}/"}
                    for t in SOURCE_TABLES if t.database == database
                ]},
            }
    specs["bankflow-gold"] = {
        "DatabaseName": "bankflow_gold",
        "TablePrefix": "",
        "Targets": {"S3Targets": [
            {"Path": f"s3://{bucket}/curated/{name}/"} for name in GOLD_DATASETS
        ]},
    }
    return specs


def deploy(glue_api, s3_api, bucket, glue_role):
    for name in DATABASES:
        try:
            glue_api.create_database(DatabaseInput={"Name": name})
            print(f"created database {name}")
        except glue_api.exceptions.AlreadyExistsException:
            print(f"database {name} exists")

    for job_name, script in JOBS.items():
        script_key = f"scripts/glue/{script}"
        s3_api.upload_file(str(PROJECT_ROOT / "glue" / "jobs" / script), bucket, script_key)
        spec = {
            "Role": glue_role,
            "Command": {"Name": "glueetl", "PythonVersion": "3",
                        "ScriptLocation": f"s3://{bucket}/{script_key}"},
            "GlueVersion": GLUE_VERSION,
            "WorkerType": "G.1X",
            "NumberOfWorkers": 2,
            "Timeout": 30,
            "MaxRetries": 0,
            "DefaultArguments": {
                "--lake_root": f"s3://{bucket}",
                "--enable-continuous-cloudwatch-log": "true",
                "--job-bookmark-option": "job-bookmark-disable",
            },
        }
        try:
            glue_api.create_job(Name=job_name, **spec)
            print(f"created job {job_name}")
        except (glue_api.exceptions.AlreadyExistsException,
                glue_api.exceptions.IdempotentParameterMismatchException):
            glue_api.update_job(JobName=job_name, JobUpdate=spec)
            print(f"updated job {job_name}")

    for name, spec in crawler_definitions(bucket).items():
        spec = dict(
            spec,
            Role=glue_role,
            SchemaChangePolicy={"UpdateBehavior": "UPDATE_IN_DATABASE", "DeleteBehavior": "LOG"},
            Configuration=json.dumps({
                "Version": 1.0,
                "CrawlerOutput": {"Partitions": {"AddOrUpdateBehavior": "InheritFromTable"}},
            }),
        )
        try:
            glue_api.create_crawler(Name=name, **spec)
            print(f"created crawler {name}")
        except glue_api.exceptions.AlreadyExistsException:
            glue_api.update_crawler(Name=name, **spec)
            print(f"updated crawler {name}")


def crawl(glue_api, names, wait_secs=20):
    for name in names:
        glue_api.start_crawler(Name=name)
        print(f"crawler {name} started")
    for name in names:
        while (crawler := glue_api.get_crawler(Name=name)["Crawler"])["State"] != "READY":
            time.sleep(wait_secs)
        status = crawler.get("LastCrawl", {}).get("Status")
        if status != "SUCCEEDED":
            raise SystemExit(f"Crawler {name} ended with {status}. Check its CloudWatch log.")
        print(f"crawler {name} succeeded")


def start_and_wait(glue_api, name, wait_secs=20):
    run_id = glue_api.start_job_run(JobName=name)["JobRunId"]
    print(f"job {name} started ({run_id})")
    while True:
        run = glue_api.get_job_run(JobName=name, RunId=run_id)["JobRun"]
        status_now = run["JobRunState"]
        if status_now == "SUCCEEDED":
            print(f"job {name} succeeded")
            return
        if status_now in ("FAILED", "STOPPED", "TIMEOUT", "ERROR", "EXPIRED"):
            raise SystemExit(f"Job {name} {status_now}: {run.get('ErrorMessage', 'see CloudWatch')}")
        time.sleep(wait_secs)


def run_all(glue_api):
    crawl(glue_api, [f"bankflow-bronze-{p}" for p in SOURCE_PREFIXES.values()])
    start_and_wait(glue_api, "bankflow-raw-to-silver")
    crawl(glue_api, [f"bankflow-silver-{p}" for p in SOURCE_PREFIXES.values()])
    start_and_wait(glue_api, "bankflow-silver-to-gold")
    crawl(glue_api, ["bankflow-gold"])


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=["deploy", "run"])
    args = parser.parse_args()

    load_dotenv(PROJECT_ROOT / ".env")
    region = os.getenv("AWS_REGION", "ap-southeast-2")
    glue_api = boto3.client("glue", region_name=region)

    if args.command == "run":
        run_all(glue_api)
        return

    bucket, glue_role = os.getenv("S3_BUCKET"), os.getenv("GLUE_ROLE_ARN")
    if not bucket or not glue_role:
        raise SystemExit("Set S3_BUCKET and GLUE_ROLE_ARN in .env.")
    deploy(glue_api, boto3.client("s3", region_name=region), bucket, glue_role)


if __name__ == "__main__":
    main()
