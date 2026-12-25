# full   = read the whole table every time
# append = logs that never change, read only new rows
# upsert = rows can change (PENDING to COMPLETED), read new and updated rows
# the cbs_*_reference tables are just copies of core ids, so they are skipped
from dataclasses import dataclass


@dataclass(frozen=True)
class TableSpec:
    database: str
    name: str
    key_column: str
    load_mode: str


# database name -> short prefix used for Glue Catalog table names
SOURCE_PREFIXES = {
    "banking_cbs": "cbs",
    "internet_banking": "ib",
    "mobile_banking": "mb",
}

SOURCE_TABLES = (
    TableSpec("banking_cbs", "branches", "branch_id", "full"),
    TableSpec("banking_cbs", "products", "product_id", "full"),
    TableSpec("banking_cbs", "customers", "customer_id", "full"),
    TableSpec("banking_cbs", "accounts", "account_id", "full"),
    TableSpec("banking_cbs", "loans", "loan_id", "full"),
    TableSpec("banking_cbs", "transactions", "transaction_id", "upsert"),
    TableSpec("internet_banking", "users", "internet_user_id", "full"),
    TableSpec("internet_banking", "login_activity", "login_id", "append"),
    TableSpec("internet_banking", "sessions", "session_id", "append"),
    TableSpec("internet_banking", "transactions", "internet_transaction_id", "upsert"),
    TableSpec("internet_banking", "payments", "payment_id", "upsert"),
    TableSpec("mobile_banking", "users", "mobile_user_id", "full"),
    TableSpec("mobile_banking", "login_activity", "login_id", "append"),
    TableSpec("mobile_banking", "app_sessions", "session_id", "append"),
    TableSpec("mobile_banking", "app_activity", "activity_id", "append"),
    TableSpec("mobile_banking", "transactions", "mobile_transaction_id", "upsert"),
)
