# Glue job: build the reporting tables in curated/
# RWF and USD are never added together
import argparse
import sys

from pyspark.sql import SparkSession
from pyspark.sql import functions as F

MONEY = "decimal(20,2)"


def total_in(column, currency, currency_column="currency"):
    amount = F.when(F.col(currency_column) == currency, F.col(column))
    return F.coalesce(F.sum(amount), F.lit(0)).cast(MONEY)


def count_if_true(condition):
    return F.sum(F.when(condition, 1).otherwise(0))


def blanks_to_zero(data, columns):
    return data.fillna(0, subset=columns)


def customer_360(src):
    accounts = src["cbs_accounts"]
    per_account_holder = accounts.groupBy("customer_id").agg(
        F.count("*").alias("accounts_total"),
        count_if_true(F.col("account_status") == "ACTIVE").alias("accounts_active"),
        total_in("current_balance", "RWF").alias("balance_rwf"),
        total_in("current_balance", "USD").alias("balance_usd"))

    per_borrower = src["cbs_loans"].groupBy("customer_id").agg(
        F.count("*").alias("loans_total"),
        count_if_true(F.col("loan_status") == "DEFAULTED").alias("loans_defaulted"),
        total_in("outstanding_balance", "RWF").alias("loan_outstanding_rwf"),
        total_in("outstanding_balance", "USD").alias("loan_outstanding_usd"))

    core_usage = (
        src["cbs_transactions"].filter(F.col("transaction_status") == "COMPLETED")
        .join(accounts.select("account_id", "customer_id"), "account_id")
        .groupBy("customer_id")
        .agg(F.count("*").alias("core_txn_completed"),
             F.max("transaction_timestamp").alias("last_core_txn_at")))

    def count_by_customer(events, users, user_key, name):
        return (events.join(users.select(user_key, "customer_id"), user_key)
                .groupBy("customer_id").agg(F.count("*").alias(name)))

    web_logins = count_by_customer(
        src["ib_login_activity"].filter(F.col("login_status") == "SUCCESS"),
        src["ib_users"], "internet_user_id", "internet_logins")
    app_visits = count_by_customer(
        src["mb_app_sessions"], src["mb_users"], "mobile_user_id", "mobile_sessions")

    def count_completed(data, name):
        return (data.filter(F.col("transaction_status") == "COMPLETED")
                .groupBy("customer_id").agg(F.count("*").alias(name)))

    combined = src["cbs_customers"].select(
        "customer_id", "first_name", "last_name", "gender", "city", "country",
        "customer_segment", "registration_date",
        F.floor(F.months_between(F.current_date(), "date_of_birth") / 12).cast("int").alias("age"))

    for part in (
        per_account_holder, per_borrower, core_usage,
        src["ib_users"].select("customer_id", F.lit(True).alias("has_internet_banking")),
        src["mb_users"].select("customer_id", F.lit(True).alias("has_mobile_banking")),
        web_logins, app_visits,
        count_completed(src["ib_transactions"], "internet_txn_completed"),
        count_completed(src["mb_transactions"], "mobile_txn_completed"),
    ):
        combined = combined.join(part, "customer_id", "left")

    combined = blanks_to_zero(combined, [
        "accounts_total", "accounts_active", "balance_rwf", "balance_usd", "loans_total",
        "loans_defaulted", "loan_outstanding_rwf", "loan_outstanding_usd", "core_txn_completed",
        "internet_logins", "mobile_sessions", "internet_txn_completed", "mobile_txn_completed"])
    combined = combined.fillna(False, subset=["has_internet_banking", "has_mobile_banking"])

    internet, mobile = F.col("has_internet_banking"), F.col("has_mobile_banking")
    return combined.withColumn(
        "digital_profile",
        F.when(internet & mobile, "BOTH")
         .when(internet, "INTERNET_ONLY")
         .when(mobile, "MOBILE_ONLY")
         .otherwise("NONE"))


def daily_transaction_summary(src):
    def same_shape(data, source, type_column, amount_column, time_column, status_column):
        return data.select(
            F.to_date(time_column).alias("transaction_date"),
            F.lit(source).alias("source_system"),
            F.col("transaction_channel").alias("channel"),
            F.col(type_column).alias("transaction_type"),
            "currency",
            F.col(status_column).alias("status"),
            F.col(amount_column).alias("amount"))

    standard = ("transaction_type", "transaction_amount",
                "transaction_timestamp", "transaction_status")
    all_txns = (
        same_shape(src["cbs_transactions"], "CORE", *standard)
        .unionByName(same_shape(src["ib_transactions"], "INTERNET_BANKING", *standard))
        .unionByName(same_shape(src["mb_transactions"], "MOBILE_BANKING", *standard))
        .unionByName(same_shape(src["ib_payments"], "INTERNET_BANKING", "payment_type",
                               "payment_amount", "payment_timestamp", "payment_status")))

    return all_txns.groupBy(
        "transaction_date", "source_system", "channel", "transaction_type", "currency", "status"
    ).agg(F.count("*").alias("transaction_count"),
          F.sum("amount").cast(MONEY).alias("total_amount"))


def branch_performance(src):
    accounts = src["cbs_accounts"]
    per_account_holder = accounts.groupBy("branch_id").agg(
        F.count("*").alias("accounts_total"),
        count_if_true(F.col("account_status") == "ACTIVE").alias("accounts_active"),
        F.countDistinct("customer_id").alias("customers"),
        total_in("current_balance", "RWF").alias("deposits_rwf"),
        total_in("current_balance", "USD").alias("deposits_usd"))

    txn_totals = (
        src["cbs_transactions"].filter(F.col("transaction_status") == "COMPLETED")
        .join(accounts.select("account_id", "branch_id"), "account_id")
        .groupBy("branch_id")
        .agg(F.count("*").alias("completed_txn_count"),
             total_in("transaction_amount", "RWF").alias("completed_value_rwf"),
             total_in("transaction_amount", "USD").alias("completed_value_usd")))

    loan_totals = src["cbs_loans"].groupBy("branch_id").agg(
        F.count("*").alias("loans_total"),
        count_if_true(F.col("loan_status") == "DEFAULTED").alias("loans_defaulted"),
        total_in("outstanding_balance", "RWF").alias("loan_outstanding_rwf"),
        total_in("outstanding_balance", "USD").alias("loan_outstanding_usd"))

    combined = src["cbs_branches"].select("branch_id", "branch_name", "city", "region")
    for part in (per_account_holder, txn_totals, loan_totals):
        combined = combined.join(part, "branch_id", "left")

    return blanks_to_zero(combined, [c for c in combined.columns
                                if c not in ("branch_id", "branch_name", "city", "region")])


def loan_portfolio(src):
    return (
        src["cbs_loans"]
        .join(src["cbs_branches"].select("branch_id", "branch_name", "region"), "branch_id")
        .join(src["cbs_products"].select("product_id", "product_name", "product_category"),
              "product_id")
        .groupBy("branch_id", "branch_name", "region", "product_name", "product_category",
                 "currency", "loan_status", F.year("loan_start_date").alias("start_year"))
        .agg(F.count("*").alias("loan_count"),
             F.sum("loan_amount").cast(MONEY).alias("principal_amount"),
             F.sum("outstanding_balance").cast(MONEY).alias("outstanding_balance"),
             F.round(F.avg("interest_rate"), 2).cast("double").alias("avg_interest_rate")))


def digital_banking_daily(src):
    def per_channel(logins, sessions, user_key, channel):
        logins_by_day = logins.groupBy(F.to_date("login_timestamp").alias("activity_date")).agg(
            F.count("*").alias("login_attempts"),
            count_if_true(F.col("login_status") == "FAILED").alias("failed_logins"),
            F.countDistinct(F.when(F.col("login_status") == "SUCCESS", F.col(user_key)))
             .alias("active_users"))
        sessions_by_day = sessions.groupBy(F.to_date("session_start").alias("activity_date")).agg(
            F.count("*").alias("sessions"),
            F.round(F.avg("session_duration_seconds"), 1).alias("avg_session_seconds"))
        by_day = logins_by_day.join(sessions_by_day, "activity_date", "full")
        by_day = blanks_to_zero(by_day, ["login_attempts", "failed_logins", "active_users", "sessions"])
        return by_day.withColumn("channel", F.lit(channel))

    return per_channel(
        src["ib_login_activity"], src["ib_sessions"], "internet_user_id", "INTERNET"
    ).unionByName(per_channel(
        src["mb_login_activity"], src["mb_app_sessions"], "mobile_user_id", "MOBILE"))


def mobile_feature_usage(src):
    return (
        src["mb_app_activity"]
        .groupBy(F.trunc("activity_timestamp", "month").alias("usage_month"),
                 "feature_name", "activity_type", "device_type")
        .agg(F.count("*").alias("event_count"),
             F.countDistinct("mobile_user_id").alias("unique_users")))


GOLD_DATASETS = {
    "customer_360": customer_360,
    "daily_transaction_summary": daily_transaction_summary,
    "branch_performance": branch_performance,
    "loan_portfolio": loan_portfolio,
    "digital_banking_daily": digital_banking_daily,
    "mobile_feature_usage": mobile_feature_usage,
}

SILVER_TABLES = {
    "banking_cbs": ["branches", "products", "customers", "accounts", "loans", "transactions"],
    "internet_banking": ["users", "login_activity", "sessions", "transactions", "payments"],
    "mobile_banking": ["users", "login_activity", "app_sessions", "app_activity", "transactions"],
}
PREFIXES = {"banking_cbs": "cbs", "internet_banking": "ib", "mobile_banking": "mb"}


def read_silver(spark, lake_root):
    return {
        f"{PREFIXES[database]}_{table}":
            spark.read.parquet(f"{lake_root}/processed/{database}/{table}/")
        for database, tables in SILVER_TABLES.items()
        for table in tables
    }


def parse_args(argv):
    parser = argparse.ArgumentParser()
    parser.add_argument("--lake_root", required=True, help="s3://bucket or a local folder")
    return parser.parse_known_args(argv)[0]


def main(argv=None):
    args = parse_args(sys.argv[1:] if argv is None else argv)
    lake_root = args.lake_root.rstrip("/")
    spark = (SparkSession.builder.appName("bankflow-silver-to-gold")
             .config("spark.sql.session.timeZone", "UTC")
             .config("spark.sql.parquet.outputTimestampType", "TIMESTAMP_MICROS")
             .getOrCreate())

    silver_tables = read_silver(spark, lake_root)
    for name, builder in GOLD_DATASETS.items():
        out_path = f"{lake_root}/curated/{name}/"
        builder(silver_tables).coalesce(1).write.mode("overwrite").parquet(out_path)
        print(f"{name}: {spark.read.parquet(out_path).count()} rows")


if __name__ == "__main__":
    main()
