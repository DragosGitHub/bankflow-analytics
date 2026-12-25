# Glue job: clean the raw files and write them to processed/
import argparse
import sys
from datetime import datetime, timezone

from pyspark.sql import SparkSession, Window
from pyspark.sql import functions as F
from pyspark.sql.types import StringType

STATUSES = ["COMPLETED", "PENDING", "FAILED"]
CURRENCIES = ["RWF", "USD"]
LOGIN_STATUSES = ["SUCCESS", "FAILED"]


def make_rule(primary_key, required, mode="history", upper=(), lower=(), names=(),
          allowed=None, positive=(), parents=()):
    # parents = (my columns, parent table, parent columns)
    return {
        "primary_key": primary_key,
        "mode": mode,
        "required": [primary_key, *required],
        "upper": list(upper),
        "lower": list(lower),
        "names": list(names),
        "allowed": allowed or {},
        "positive": list(positive),
        "parents": list(parents),
    }


CUSTOMER = (["customer_id"], "banking_cbs.customers", ["customer_id"])
# the account must belong to the same customer
OWNED_ACCOUNT = (["account_id", "customer_id"], "banking_cbs.accounts",
                 ["account_id", "customer_id"])

# parents must come before the tables that point to them
CLEANING_RULES = {
    "banking_cbs.branches": make_rule(
        "branch_id", ["branch_name", "region"], mode="snapshot",
        upper=["branch_code"], names=["city", "country"]),
    "banking_cbs.products": make_rule(
        "product_id", ["product_name", "product_category"], mode="snapshot",
        upper=["product_type"]),
    "banking_cbs.customers": make_rule(
        "customer_id", ["first_name", "last_name", "email"], mode="snapshot",
        upper=["gender"], lower=["email"], names=["first_name", "last_name", "city", "country"],
        allowed={"customer_segment": ["Retail", "SME", "Corporate"]}),
    "banking_cbs.accounts": make_rule(
        "account_id", ["customer_id", "branch_id", "product_id", "current_balance"],
        mode="snapshot", upper=["account_type", "account_status", "currency"],
        allowed={"currency": CURRENCIES},
        parents=[CUSTOMER,
                 (["branch_id"], "banking_cbs.branches", ["branch_id"]),
                 (["product_id"], "banking_cbs.products", ["product_id"])]),
    "banking_cbs.loans": make_rule(
        "loan_id", ["customer_id", "branch_id", "product_id", "loan_amount"], mode="snapshot",
        upper=["loan_status", "currency"], positive=["loan_amount"],
        allowed={"currency": CURRENCIES, "loan_status": ["ACTIVE", "PAID", "DEFAULTED"]},
        parents=[CUSTOMER,
                 (["branch_id"], "banking_cbs.branches", ["branch_id"]),
                 (["product_id"], "banking_cbs.products", ["product_id"])]),
    "banking_cbs.transactions": make_rule(
        "transaction_id", ["account_id", "transaction_amount", "transaction_timestamp"],
        upper=["transaction_type", "transaction_status", "transaction_channel", "currency"],
        positive=["transaction_amount"],
        allowed={"currency": CURRENCIES, "transaction_status": STATUSES},
        parents=[(["account_id"], "banking_cbs.accounts", ["account_id"])]),
    "internet_banking.users": make_rule(
        "internet_user_id", ["customer_id"], mode="snapshot",
        upper=["user_status"], parents=[CUSTOMER]),
    "internet_banking.login_activity": make_rule(
        "login_id", ["internet_user_id", "login_timestamp"],
        upper=["login_status", "device_type"], allowed={"login_status": LOGIN_STATUSES},
        parents=[(["internet_user_id"], "internet_banking.users", ["internet_user_id"])]),
    "internet_banking.sessions": make_rule(
        "session_id", ["internet_user_id", "session_start", "session_end"],
        upper=["device_type"], positive=["session_duration_seconds"],
        parents=[(["internet_user_id"], "internet_banking.users", ["internet_user_id"])]),
    "internet_banking.transactions": make_rule(
        "internet_transaction_id", ["account_id", "customer_id", "transaction_timestamp"],
        upper=["transaction_type", "transaction_status", "transaction_channel", "currency"],
        positive=["transaction_amount"],
        allowed={"currency": CURRENCIES, "transaction_status": STATUSES},
        parents=[OWNED_ACCOUNT]),
    "internet_banking.payments": make_rule(
        "payment_id", ["account_id", "customer_id", "payment_timestamp"],
        upper=["payment_type", "payment_status", "transaction_channel", "currency"],
        positive=["payment_amount"],
        allowed={"currency": CURRENCIES, "payment_status": STATUSES},
        parents=[OWNED_ACCOUNT]),
    "mobile_banking.users": make_rule(
        "mobile_user_id", ["customer_id"], mode="snapshot",
        upper=["device_type", "user_status"], parents=[CUSTOMER]),
    "mobile_banking.login_activity": make_rule(
        "login_id", ["mobile_user_id", "login_timestamp"],
        upper=["login_status", "device_type"], allowed={"login_status": LOGIN_STATUSES},
        parents=[(["mobile_user_id"], "mobile_banking.users", ["mobile_user_id"])]),
    "mobile_banking.app_sessions": make_rule(
        "session_id", ["mobile_user_id", "session_start", "session_end"],
        upper=["device_type"], positive=["session_duration_seconds"],
        parents=[(["mobile_user_id"], "mobile_banking.users", ["mobile_user_id"])]),
    "mobile_banking.app_activity": make_rule(
        "activity_id", ["mobile_user_id", "activity_timestamp", "feature_name"],
        upper=["activity_type", "device_type"],
        parents=[(["mobile_user_id"], "mobile_banking.users", ["mobile_user_id"])]),
    "mobile_banking.transactions": make_rule(
        "mobile_transaction_id", ["account_id", "customer_id", "transaction_timestamp"],
        upper=["transaction_type", "transaction_status", "transaction_channel", "currency"],
        positive=["transaction_amount"],
        allowed={"currency": CURRENCIES, "transaction_status": STATUSES},
        parents=[OWNED_ACCOUNT]),
}


def latest_rows(bronze, rule):
    last_full_load = bronze.filter(F.col("extract_type") == "FULL").agg(
        F.max("extract_timestamp")).first()[0]
    if last_full_load is None:
        raise ValueError("No full extract found. Run extract.py --full.")

    if rule["mode"] == "snapshot":
        # newest copy only, so deleted rows go away
        in_scope = bronze.filter(F.col("extract_timestamp") == F.lit(last_full_load))
    else:
        in_scope = bronze.filter(F.col("extract_timestamp") >= F.lit(last_full_load))

    latest_first = Window.partitionBy(rule["primary_key"]).orderBy(
        F.col("extract_timestamp").desc(), F.col("extract_run_id").desc())
    return (in_scope.withColumn("_version", F.row_number().over(latest_first))
            .filter(F.col("_version") == 1)
            .drop("_version", "ingest_date", "run_id"))


def tidy_name(column):
    value = F.col(column)
    single_case = (value == F.upper(value)) | (value == F.lower(value))
    return F.when(single_case, F.initcap(value)).otherwise(value)


def clean_text(data, rule):
    data = data.toDF(*[name.strip().lower() for name in data.columns])

    for field in data.schema.fields:
        if isinstance(field.dataType, StringType):
            stripped = F.trim(F.col(field.name))
            data = data.withColumn(field.name, F.when(stripped == "", None).otherwise(stripped))

    for column in rule["upper"]:
        data = data.withColumn(column, F.upper(column))
    for column in rule["lower"]:
        data = data.withColumn(column, F.lower(column))
    for column in rule["names"]:
        data = data.withColumn(column, tidy_name(column))

    if "customer_segment" in data.columns:
        # initcap would turn SME into Sme
        segment = F.lower("customer_segment")
        data = data.withColumn(
            "customer_segment",
            F.when(segment == "sme", "SME")
             .when(segment == "retail", "Retail")
             .when(segment == "corporate", "Corporate")
             .otherwise(F.col("customer_segment")))
    return data


def split_good_and_bad(data, rule, silver_tables):
    problems = []
    for column in rule["required"]:
        problems.append(F.when(F.col(column).isNull(), f"missing {column}"))
    for column, values in rule["allowed"].items():
        problems.append(F.when(
            F.col(column).isNull() | ~F.col(column).isin(values), f"invalid {column}"))
    for column in rule["positive"]:
        problems.append(F.when(F.col(column) <= 0, f"non-positive {column}"))

    for number, (columns, parent, parent_columns) in enumerate(rule["parents"]):
        flag = f"_parent_{number}"
        keys = silver_tables[parent].select(
            *[F.col(p).alias(c) for c, p in zip(columns, parent_columns)]
        ).distinct().withColumn(flag, F.lit(True))
        data = data.join(keys, on=columns, how="left")
        problems.append(F.when(F.col(flag).isNull(), f"no matching row in {parent}"))

    flag_columns = [c for c in data.columns if c.startswith("_parent_")]
    why = F.concat_ws("; ", *problems) if problems else F.lit("")
    flagged = data.withColumn("reject_reason", why).drop(*flag_columns)

    good = flagged.filter(F.col("reject_reason") == "").drop("reject_reason")
    bad = flagged.filter(F.col("reject_reason") != "")
    return good, bad


def clean_table(spark, lake_root, name, silver_tables, loaded_at):
    database, table = name.split(".")
    rule = CLEANING_RULES[name]

    bronze = spark.read.option("mergeSchema", "true").parquet(
        f"{lake_root}/raw/{database}/{table}/")
    bronze_total = bronze.count()

    latest = latest_rows(bronze, rule)
    latest_total = latest.count()

    tidy = clean_text(latest, rule)
    good, bad = split_good_and_bad(tidy, rule, silver_tables)

    # joins move columns around, put them back
    columns = tidy.columns
    good = good.select(*columns).withColumn("silver_processed_at", F.lit(loaded_at))
    out_path = f"{lake_root}/processed/{database}/{table}/"
    good.coalesce(1).write.mode("overwrite").parquet(out_path)
    bad.select(*columns, "reject_reason").coalesce(1).write.mode("overwrite").parquet(
        f"{lake_root}/processed/_rejected/{database}/{table}/")

    # read it back so later joins use the saved data
    silver_tables[name] = spark.read.parquet(out_path)
    good_total = silver_tables[name].count()

    return (database, table, bronze_total, bronze_total - latest_total,
            latest_total - good_total, good_total)


def parse_args(argv):
    parser = argparse.ArgumentParser()
    parser.add_argument("--lake_root", required=True, help="s3://bucket or a local folder")
    parser.add_argument("--max_reject_pct", type=float, default=5.0)
    # Glue passes extra arguments, ignore them
    return parser.parse_known_args(argv)[0]


def build_spark():
    return (SparkSession.builder.appName("bankflow-raw-to-silver")
            .config("spark.sql.session.timeZone", "UTC")
            .config("spark.sql.parquet.inferTimestampNTZ.enabled", "false")
            .config("spark.sql.parquet.outputTimestampType", "TIMESTAMP_MICROS")
            .getOrCreate())


def main(argv=None):
    args = parse_args(sys.argv[1:] if argv is None else argv)
    lake_root = args.lake_root.rstrip("/")
    spark = build_spark()
    loaded_at = datetime.now(timezone.utc).replace(tzinfo=None)

    silver_tables, stats = {}, []
    for name in CLEANING_RULES:
        row = clean_table(spark, lake_root, name, silver_tables, loaded_at)
        stats.append((*row, loaded_at))
        print(f"{name}: raw={row[2]} superseded={row[3]} rejected={row[4]} written={row[5]}")

    spark.createDataFrame(stats, (
        "source_database string, source_table string, raw_rows long, superseded_rows long, "
        "rejected_rows long, written_rows long, checked_at timestamp"
    )).coalesce(1).write.mode("append").parquet(f"{lake_root}/curated/data_quality_results/")

    failed_tables = [
        f"{m[0]}.{m[1]}" for m in stats
        if m[4] * 100 > args.max_reject_pct * (m[4] + m[5])
    ]
    if failed_tables:
        raise RuntimeError(f"Too many rejected rows in: {', '.join(failed_tables)}")


if __name__ == "__main__":
    main()
